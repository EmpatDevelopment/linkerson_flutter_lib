import 'package:linkerson_flutter_lib/src/core/utils/android_referrer.dart';
import 'package:linkerson_flutter_lib/src/core/utils/device.dart';
import 'package:linkerson_flutter_lib/src/datasource/links_local_datasource.dart';
import 'package:linkerson_flutter_lib/src/datasource/links_remote_datasource.dart';
import 'package:linkerson_flutter_lib/src/model/deeplink_payload_response.dart';
import 'package:linkerson_flutter_lib/src/model/deeplink_response.dart';
import 'package:linkerson_flutter_lib/src/fingerprint/fingerprint_device_info.dart';
import 'package:linkerson_flutter_lib/src/fingerprint/fingerprint_screen_info.dart';
import 'package:linkerson_flutter_lib/src/fingerprint/fingerprint_time_info.dart';
import 'package:linkerson_flutter_lib/src/model/fingerprint_request_model.dart';
import 'package:linkerson_flutter_lib/src/model/match_response.dart';

class FakeRemoteDatasource implements LinksRemoteDatasource {
  FakeRemoteDatasource({
    this.fingerprintError,
    this.deepLinkError,
    this.fingerprintResponse = const MatchResponse(
      payload: {'payload': 'fingerprint-payload'},
      confidence: 1.0,
    ),
  });

  final Object? fingerprintError;
  final Object? deepLinkError;
  final MatchResponse fingerprintResponse;

  int submitFingerprintCalls = 0;
  int getDeeplinkCalls = 0;
  int postDeeplinkCalls = 0;
  String? lastReferrerCode;
  String? lastDeepLinkIdentifier;
  String? lastPayload;

  @override
  Future<MatchResponse> submitFingerprint({
    required FingerprintRequestModel fingerprint,
    String? referrerCode,
  }) async {
    submitFingerprintCalls++;
    lastReferrerCode = referrerCode;

    if (fingerprintError != null) {
      throw fingerprintError!;
    }

    return fingerprintResponse;
  }

  @override
  Future<DeeplinkPayloadResponse> getDeeplink(String deepLinkIdentifier) async {
    getDeeplinkCalls++;
    lastDeepLinkIdentifier = deepLinkIdentifier;

    if (deepLinkError != null) {
      throw deepLinkError!;
    }

    return const DeeplinkPayloadResponse(payload: {'payload': 'deeplink-payload'});
  }

  @override
  Future<DeeplinkResponse> generateDeeplink(String payload) async {
    postDeeplinkCalls++;
    lastPayload = payload.toString();

    if (deepLinkError != null) {
      throw deepLinkError!;
    }

    return const DeeplinkResponse(
      url: 'https://example.com/deeplink',
      linkId: '123',
    );
  }
}

class FakeLocalDatasource implements LinksLocalDatasource {
  FakeLocalDatasource({required this.isFirstLaunchValue});

  final bool isFirstLaunchValue;
  int markCompletedCalls = 0;
  String? _deviceId;

  @override
  Future<bool> isFirstLaunch() async => isFirstLaunchValue;

  @override
  Future<void> markFirstLaunchCompleted() async {
    markCompletedCalls++;
  }

  @override
  Future<String> getOrCreateDeviceId() async {
    _deviceId ??= 'test-device-id';
    return _deviceId!;
  }
}

class FakeReferrerCodeProvider implements ReferrerCodeProvider {
  const FakeReferrerCodeProvider(this.value);

  final String? value;

  @override
  Future<String?> getReferrerCode() async => value;
}

FingerprintRequestModel sampleFingerprint() {
  return const FingerprintRequestModel(
    screenInfo: FingerprintScreenInfo(
      widthDevicePx: 1000,
      heightDevicePx: 2000,
      widthCssPx: 500,
      heightCssPx: 1000,
      pixelRatio: 2,
      shortestSide: 500,
    ),
    deviceInfo: FingerprintDeviceInfo(
      platform: 'android',
      model: 'Pixel',
      os: 'android',
      osVersion: '14',
      hasTouch: true,
      touchPoints: 10,
    ),
    timeInfo: FingerprintTimeInfo(
      date: '2026-01-01',
      time: '10:00:00',
      timezone: 'UTC',
      language: 'en-US',
    ),
    formFactor: DeviceType.mobile,
    cpuCores: 8,
  );
}
