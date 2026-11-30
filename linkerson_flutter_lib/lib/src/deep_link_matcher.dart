import 'package:linkerson_flutter_lib/src/core/error/error_handler.dart';
import 'package:linkerson_flutter_lib/src/core/utils/type_aliases.dart';
import 'package:linkerson_flutter_lib/src/datasource/links_remote_datasource.dart';
import 'package:linkerson_flutter_lib/src/model/deeplink_payload_response.dart';
import 'package:linkerson_flutter_lib/src/model/deeplink_response.dart';

class DeepLinkMatcher {
  DeepLinkMatcher({required DeeplinkRemoteDatasource remoteDatasource})
    : _remoteDatasource = remoteDatasource;

  final DeeplinkRemoteDatasource _remoteDatasource;

  FutureFailable<DeeplinkPayloadResponse> getDeeplink({
    required String deepLinkIdentifier,
  }) => safeCall(() => _remoteDatasource.getDeeplink(deepLinkIdentifier));

  FutureFailable<DeeplinkResponse> generateDeeplink(String payload) =>
      safeCall(() => _remoteDatasource.generateDeeplink(payload));
}
