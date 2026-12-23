import 'dart:convert';

import 'package:shelf/shelf.dart';

/// An error that is safe to return to the client.
class ApiException implements Exception {
  ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

Response jsonResponse(Object? data, {int status = 200}) {
  return Response(
    status,
    body: jsonEncode(data),
    headers: {'content-type': 'application/json'},
  );
}

Future<Map<String, dynamic>> readJsonBody(Request request) async {
  final raw = await request.readAsString();
  if (raw.trim().isEmpty) return {};

  final Object? decoded;
  try {
    decoded = jsonDecode(raw);
  } on FormatException {
    throw ApiException(400, 'Request body is not valid JSON');
  }

  if (decoded is! Map<String, dynamic>) {
    throw ApiException(400, 'Request body must be a JSON object');
  }
  return decoded;
}

/// Converts a database row to something `jsonEncode` understands
/// (DateTime -> ISO-8601 string).
Map<String, dynamic> rowToJson(Map<String, dynamic> row) {
  return row.map((key, value) {
    if (value is DateTime) return MapEntry(key, value.toIso8601String());
    return MapEntry(key, value);
  });
}

List<Map<String, dynamic>> rowsToJson(Iterable<Map<String, dynamic>> rows) {
  return rows.map(rowToJson).toList();
}

final _uuidPattern = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

/// Validates a UUID path/query value before it reaches PostgreSQL.
String requireUuid(String? value, {String field = 'id'}) {
  if (value == null || !_uuidPattern.hasMatch(value)) {
    throw ApiException(400, '$field must be a valid UUID');
  }
  return value;
}
