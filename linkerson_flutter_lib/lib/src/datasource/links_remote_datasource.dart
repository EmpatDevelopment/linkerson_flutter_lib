import 'package:dio/dio.dart';
import 'package:linkerson_flutter_lib/src/core/network/api_endpoint.dart';
import 'package:linkerson_flutter_lib/src/model/deeplink_payload_response.dart';
import 'package:linkerson_flutter_lib/src/model/deeplink_response.dart';
import 'package:linkerson_flutter_lib/src/model/fingerprint_request_model.dart';
import 'package:linkerson_flutter_lib/src/model/match_response.dart';

abstract class FingerprintRemoteDatasource {
  Future<MatchResponse> submitFingerprint({
    required FingerprintRequestModel fingerprint,
    String? referrerCode,
  });
}

abstract class DeeplinkRemoteDatasource {
  Future<DeeplinkPayloadResponse> getDeeplink(String deepLinkIdentifier);

  Future<DeeplinkResponse> generateDeeplink(String payload);
}

abstract class LinksRemoteDatasource
    implements FingerprintRemoteDatasource, DeeplinkRemoteDatasource {}

class LinksRemoteDatasourceImpl implements LinksRemoteDatasource {
  LinksRemoteDatasourceImpl({required this.dio});

  final Dio dio;

  @override
  Future<MatchResponse> submitFingerprint({
    required FingerprintRequestModel fingerprint,
    String? referrerCode,
  }) async {
    final response = await dio.post(
      ApiEndpoint.sendFingerprint.path,
      data: fingerprint.toRequestBody(referrerCode: referrerCode),
    );

    return MatchResponse.fromJson(response.data);
  }

  @override
  Future<DeeplinkPayloadResponse> getDeeplink(String deepLinkIdentifier) async {
    final response = await dio.get(
      ApiEndpoint.handlePostDeeplink.path,
      queryParameters: {
        'link_id': deepLinkIdentifier,
      },
    );

    return DeeplinkPayloadResponse.fromJson(response.data);
  }

  @override
  Future<DeeplinkResponse> generateDeeplink(String payload) async {
    final response = await dio.post(
      ApiEndpoint.handlePostDeeplink.path,
      data: payload,
    );

    return DeeplinkResponse.fromJson(response.data);
  }
}
