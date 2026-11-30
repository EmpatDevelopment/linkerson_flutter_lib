import 'dart:convert';

/// Ensures that the provided data is a [Map<String, dynamic>]
/// and converts it if necessary.

Map<String, dynamic> requireJsonMap(Object? data) {
  if (data is Map<String, dynamic>) {
    return data;
  }

  if (data is Map) {
    return Map<String, dynamic>.from(data);
  }

  throw const FormatException('Invalid response payload format');
}

Map<String, dynamic> requireJsonMapFromData(Object? data) {
  final root = requireJsonMap(data);
  final nestedData = root['data'];

  if (nestedData is Map<String, dynamic>) {
    return nestedData;
  }

  if (nestedData is Map) {
    return Map<String, dynamic>.from(nestedData);
  }

  return root;
}

/// Parses a dynamic value as [Map<String, dynamic>].
/// Supports both direct map values and JSON-encoded strings.
/// Returns null if value is null.
/// Throws [FormatException] if the value cannot be parsed.
Map<String, dynamic>? parseJsonPayload(dynamic value) {
  if (value == null) return null;
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  if (value is String) {
    try {
      final decoded = jsonDecode(value);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      throw const FormatException('Invalid JSON string in payload');
    }
    throw const FormatException('Invalid payload string: not a JSON object');
  }
  throw const FormatException('Invalid payload type: expected Map or JSON string');
}
