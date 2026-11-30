import 'dart:convert';

import 'package:linkerson_flutter_lib/src/model/link_metadata.dart';

class GenerateDeeplinkRequest {
  const GenerateDeeplinkRequest({
    required this.payloadJson,
    this.metadata,
  });

  final Map<String, dynamic> payloadJson;
  final LinkMetadata? metadata;

  String toJsonString() => jsonEncode({
    'payload_json': jsonEncode(payloadJson),
    if (metadata != null) 'metadata': metadata!.toJson(),
  });
}
