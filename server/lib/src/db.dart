import 'package:postgres/postgres.dart';

import 'config.dart';

/// Thin wrapper around a PostgreSQL connection pool.
class Db {
  Db(this._pool);

  final Pool _pool;

  /// Creates a pool from a `postgres://...` connection string (e.g. Neon).
  factory Db.connect(Config config) {
    final uri = Uri.parse(config.databaseUrl);
    final userInfo = uri.userInfo.split(':');

    final endpoint = Endpoint(
      host: uri.host,
      port: uri.hasPort ? uri.port : 5432,
      database: uri.pathSegments.isEmpty ? 'postgres' : uri.pathSegments.first,
      username: userInfo.first,
      password: userInfo.length > 1 ? userInfo.sublist(1).join(':') : '',
    );

    final pool = Pool.withEndpoints(
      [endpoint],
      settings: const PoolSettings(sslMode: SslMode.require),
    );
    return Db(pool);
  }

  /// Runs a query. Use `@name` placeholders together with [parameters].
  Future<Result> query(String sql, {Map<String, Object?>? parameters}) {
    if (parameters == null || parameters.isEmpty) {
      return _pool.execute(sql);
    }
    return _pool.execute(Sql.named(sql), parameters: parameters);
  }

  Future<void> close() => _pool.close();
}
