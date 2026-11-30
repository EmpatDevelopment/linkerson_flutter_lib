import 'package:linkerson_flutter_lib/src/core/utils/device.dart';
import 'package:linkerson_flutter_lib/src/core/utils/platform_info.dart';
import 'package:linkerson_flutter_lib/src/fingerprint/fingerprint_device_info.dart';
import 'package:linkerson_flutter_lib/src/fingerprint/fingerprint_screen_info.dart';
import 'package:linkerson_flutter_lib/src/fingerprint/fingerprint_time_info.dart';
import 'package:linkerson_flutter_lib/src/model/fingerprint_request_model.dart';

/// Collects a comprehensive fingerprint of the device.
Future<FingerprintRequestModel> collectFingerprint() async {
  final (screenInfo, timeInfo) = await (
    FingerprintScreenInfo.collect(),
    FingerprintTimeInfo.collect(),
  ).wait;

  final deviceInfo = await FingerprintDeviceInfo.collect(
    platformType: PlatformInfo.currentPlatformType,
    shortestSide: screenInfo.shortestSide,
  );

  final formFactor = DeviceType.from(
    screenInfo.shortestSide,
  );

  return FingerprintRequestModel(
    screenInfo: screenInfo,
    deviceInfo: deviceInfo,
    timeInfo: timeInfo,
    formFactor: formFactor,
    cpuCores: PlatformInfo.cpuCoreCount,
  );
}
