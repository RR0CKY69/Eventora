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
      (Request request) => jsonResponse({
        'status': 'ok',
        'service': 'eventora-api',
        'env': config.appEnv,
      }),
    )
    ..mount('/auth', AuthRoutes(db: db, jwtSecret: config.jwtSecret).router.call)
    ..mount('/clubs', ClubRoutes(db: db, jwtSecret: config.jwtSecret).router.call)
    ..mount('/events', EventRoutes(db: db, jwtSecret: config.jwtSecret).router.call);

  final handler = Pipeline()
      .addMiddleware(corsMiddleware(allowedOrigins: config.corsAllowedOrigins))
      .addMiddleware(errorMiddleware())
      .addMiddleware(logRequests())
      .addHandler(api.call);

  final server = await shelf_io.serve(
    handler,
    InternetAddress.anyIPv4,
    config.port,
  );
  print('Eventora API listening on http://localhost:${server.port}');
}
