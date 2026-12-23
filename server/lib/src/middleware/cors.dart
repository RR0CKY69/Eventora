import 'package:shelf/shelf.dart';

/// Allows the Flutter web build to call the API from another origin.
///
/// When [allowedOrigins] is empty (or contains `*`), every origin is allowed,
/// which is fine for local development. Otherwise only the listed origins get
/// the `Access-Control-Allow-Origin` header.
Middleware corsMiddleware({List<String> allowedOrigins = const []}) {
  return (inner) {
    return (request) async {
      final origin = request.headers['origin'];

      final String? allowedOrigin;
      if (allowedOrigins.isEmpty || allowedOrigins.contains('*')) {
        allowedOrigin = '*';
      } else if (origin != null && allowedOrigins.contains(origin)) {
        allowedOrigin = origin;
      } else {
        allowedOrigin = null;
      }

      final headers = <String, String>{
        'Access-Control-Allow-Methods': 'GET, POST, PUT, PATCH, DELETE, OPTIONS',
        'Access-Control-Allow-Headers': 'Origin, Content-Type, Authorization',
        'Access-Control-Allow-Origin': ?allowedOrigin,
      };

      if (request.method == 'OPTIONS') {
        return Response.ok('', headers: headers);
      }

      final response = await inner(request);
      return response.change(headers: headers);
    };
  };
}
