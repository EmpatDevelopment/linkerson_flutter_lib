import 'package:equatable/equatable.dart';
import 'package:linkerson_flutter_lib/src/core/utils/json_map_helper.dart';

class DeeplinkResponse extends Equatable {
  const DeeplinkResponse({
    required this.url,
    required this.linkId,
  });

  final String url;
  final String linkId;

  factory DeeplinkResponse.fromJson(Map<String, dynamic> json) {
    final source = requireJsonMapFromData(json);

    final url = source['url'];
    if (url == null || url is! String) {
      throw const FormatException('Invalid or missing url in deeplink response');
    }

    final linkId = source['link_id'];
    if (linkId == null || linkId is! String) {
      throw const FormatException('Invalid or missing link_id in deeplink response');
    }

    return DeeplinkResponse(
      url: url,
      linkId: linkId,
    );
  }

  @override
  List<Object?> get props => [url, linkId];
}
