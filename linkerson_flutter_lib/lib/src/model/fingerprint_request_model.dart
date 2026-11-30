import 'package:linkerson_flutter_lib/src/core/utils/device.dart';
import 'package:linkerson_flutter_lib/src/core/utils/platform_info.dart';
import 'package:linkerson_flutter_lib/src/fingerprint/fingerprint_device_info.dart';
import 'package:linkerson_flutter_lib/src/fingerprint/fingerprint_screen_info.dart';
import 'package:linkerson_flutter_lib/src/fingerprint/fingerprint_time_info.dart';

class FingerprintRequestModel {
  final FingerprintScreenInfo screenInfo;
  final FingerprintDeviceInfo deviceInfo;
  final FingerprintTimeInfo timeInfo;
  final DeviceType formFactor;
  final int cpuCores;

  const FingerprintRequestModel({
    required this.screenInfo,
    required this.deviceInfo,
    required this.timeInfo,
    required this.formFactor,
    required this.cpuCores,
  });

  Map<String, dynamic> toRequestBody({String? referrerCode}) {
    final body = <String, dynamic>{
      'device_data': toJson(),
    };

    if (PlatformInfo.isAndroid &&
        referrerCode != null &&
        referrerCode.trim().isNotEmpty) {
      body['referrer_code'] = referrerCode.trim();
    }

    return body;
  }

  Map<String, dynamic> toJson() {
    final model = deviceInfo.model.trim();
    final os = deviceInfo.os.trim();
    final osVersion = deviceInfo.osVersion.trim();

    return {
      'platform': PlatformInfo.currentPlatform,
      'model': model.isNotEmpty ? model : PlatformInfo.unknown,
      'os': os.isNotEmpty ? os : PlatformInfo.currentPlatform,
      'os_version': osVersion.isNotEmpty ? osVersion : PlatformInfo.unknown,
      'device_type': formFactor.value,
      'screen_width_device_px': screenInfo.widthDevicePx,
      'screen_height_device_px': screenInfo.heightDevicePx,
      'screen_width_css_px': screenInfo.widthCssPx,
      'screen_height_css_px': screenInfo.heightCssPx,
      'screen_pixel_ratio': screenInfo.pixelRatio,
      'has_touch_screen': deviceInfo.hasTouch,
      'touch_screen_points': deviceInfo.touchPoints,
      'local_date': timeInfo.date,
      'local_time': timeInfo.time,
      'timezone': timeInfo.timezone,
      'device_language': timeInfo.language,
      'cpu_cores_available': cpuCores,
    };
  }
}
