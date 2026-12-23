import 'package:dotenv/dotenv.dart';

/// Runtime configuration, read from `server/.env` (or the process environment).
class Config {
  const Config({
    required this.databaseUrl,
    required this.jwtSecret,
    required this.port,
    required this.appEnv,
    required this.frontendUrl,
    required this.corsAllowedOrigins,
  });

  final String databaseUrl;
  final String jwtSecret;
  final int port;
  final String appEnv;
  final String? frontendUrl;

  /// Empty means "allow any origin" (development default).
  final List<String> corsAllowedOrigins;

  factory Config.fromEnv([DotEnv? env]) {
    final dot = env ?? (DotEnv(includePlatformEnvironment: true)..load());

    String require(String key) {
      final value = dot[key]?.trim();
      if (value == null || value.isEmpty) {
        throw StateError(
          '$key is not set. Copy server/.env.example to server/.env '
          'and fill in your values.',
        );
      }
      return value;
    }

    final frontendUrl = dot['FRONTEND_URL']?.trim();
    var origins = (dot['CORS_ALLOWED_ORIGINS'] ?? '')
        .split(',')
        .map((origin) => origin.trim())
        .where((origin) => origin.isNotEmpty)
        .toList();
    if (origins.isEmpty && frontendUrl != null && frontendUrl.isNotEmpty) {
      origins = [frontendUrl];
    }

    return Config(
      databaseUrl: require('DATABASE_URL'),
      jwtSecret: require('JWT_SECRET'),
      port: int.tryParse(dot['PORT'] ?? '') ?? 8080,
      appEnv: dot['APP_ENV'] ?? 'development',
      frontendUrl: frontendUrl,
      corsAllowedOrigins: origins,
    );
  }
}
