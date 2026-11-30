import 'package:equatable/equatable.dart';
import 'package:linkerson_flutter_lib/src/core/utils/json_map_helper.dart';

class DeeplinkPayloadResponse extends Equatable {
  const DeeplinkPayloadResponse({
    required this.payload,
  });

  final Map<String, dynamic> payload;

  factory DeeplinkPayloadResponse.fromJson(Map<String, dynamic> json) {
    final source = requireJsonMapFromData(json);

    final payload = parseJsonPayload(source['payload_json'] ?? source['payload']);
    if (payload == null) {
      throw const FormatException('Invalid or missing payload in deeplink response');
    }
    return DeeplinkPayloadResponse(payload: payload);
  }

  const DeeplinkPayloadResponse.empty() : payload = const {};

  @override
  List<Object?> get props => [payload];
}
