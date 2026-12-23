import 'dart:io';

import 'package:campus_connect_server/src/api.dart';
import 'package:campus_connect_server/src/config.dart';
import 'package:campus_connect_server/src/db.dart';
import 'package:campus_connect_server/src/middleware/cors.dart';
import 'package:campus_connect_server/src/middleware/error.dart';
import 'package:campus_connect_server/src/routes/auth_routes.dart';
import 'package:campus_connect_server/src/routes/club_routes.dart';
import 'package:campus_connect_server/src/routes/event_routes.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';

Future<void> main(List<String> args) async {
  final config = Config.fromEnv();
  final db = Db.connect(config);

  final api = Router()
    ..get(
      '/health',
      (Request request) async {
        var database = 'connected';
        try {
          await db.query('SELECT 1');
        } catch (_) {
          database = 'unavailable';
        }
        return jsonResponse(
          {
            'status': database == 'connected' ? 'ok' : 'degraded',
            'service': 'eventora-api',
            'env': config.appEnv,
            'database': database,
          },
          status: database == 'connected' ? 200 : 503,
        );
      },
    )
    ..mount('/auth', AuthRoutes(db: db, jwtSecret: config.jwtSecret).router.call)
    ..mount('/clubs', ClubRoutes(db: db, jwtSecret: config.jwtSecret).router.call)
    ..mount('/events', EventRoutes(db: db, jwtSecret: config.jwtSecret).router.call);

  final handler = Pipeline()
      .addMiddleware(corsMiddleware(allowedOrigins: config.corsAllowedOrigins))
      .addMiddleware(errorMiddleware())
      .addMiddleware(logRequests())
      .addHandler(api.call);

  // Bind all interfaces so container platforms (Vercel, Docker) can reach it.
  final server = await shelf_io.serve(
    handler,
    InternetAddress.anyIPv4,
    config.port,
  );
  print('Eventora API listening on port ${server.port}');

  // Graceful shutdown: Vercel sends SIGTERM with a 30 second grace period
  // when a container function instance scales in.
  var shuttingDown = false;
  Future<void> shutdown() async {
    if (shuttingDown) return;
    shuttingDown = true;
    stdout.writeln('Shutting down...');
    await server.close(force: true);
    await db.close();
    exit(0);
  }

  final signals = <ProcessSignal>[
    ProcessSignal.sigint,
    if (!Platform.isWindows) ProcessSignal.sigterm,
  ];
  for (final signal in signals) {
    signal.watch().listen((_) => shutdown());
  }
}
