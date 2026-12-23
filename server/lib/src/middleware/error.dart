import 'package:shelf/shelf.dart';

import '../api.dart';

/// Converts [ApiException]s (and unexpected errors) into JSON responses.
Middleware errorMiddleware() {
  return (inner) {
    return (request) async {
      try {
        return await inner(request);
      } on ApiException catch (error) {
        return jsonResponse({'error': error.message}, status: error.statusCode);
      } catch (error, stackTrace) {
        print('Unhandled error: $error\n$stackTrace');
        return jsonResponse({'error': 'Internal server error'}, status: 500);
      }
    };
  };
}
