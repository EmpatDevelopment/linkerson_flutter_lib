import 'package:device_info_plus/device_info_plus.dart';
import 'package:linkerson_flutter_lib/src/core/utils/device.dart';
import 'package:linkerson_flutter_lib/src/core/utils/platform_info.dart';
import 'package:linkerson_flutter_lib/src/fingerprint/android_touch_point.dart';

class FingerprintDeviceInfo {
  static const int _tabletTouchPoints = 11;
  static const int _phoneTouchPoints = 5;

  final String platform;
  final String model;
  final String os;
  final String osVersion;
  final bool hasTouch;
  final int touchPoints;

  const FingerprintDeviceInfo({
    required this.platform,
    required this.model,
    required this.os,
    required this.osVersion,
    required this.hasTouch,
    required this.touchPoints,
  });

  static Future<FingerprintDeviceInfo> collect({
    required PlatformType platformType,
    required double shortestSide,
  }) async {
    final plugin = DeviceInfoPlugin();

    switch (platformType) {
      case PlatformType.android:
        return _fromAndroid(await plugin.androidInfo);
      case PlatformType.ios:
        return _fromIos(await plugin.iosInfo, shortestSide);
      case PlatformType.unknown:
        return _unknown();
    }
  }

  static FingerprintDeviceInfo _fromAndroid(AndroidDeviceInfo a) {
    final features = a.systemFeatures.toSet();

    return FingerprintDeviceInfo(
      platform: PlatformInfo.androidName,
      model: a.model,
      os: PlatformInfo.androidName,
      osVersion: a.version.release,
      hasTouch: AndroidTouchPoint.androidHasTouchScreen(features),
      touchPoints: AndroidTouchPoint.androidTouchPointsFromSystemFeatures(
        features,
      ),
    );
  }

  static FingerprintDeviceInfo _fromIos(
    IosDeviceInfo i,
    double shortestSide,
  ) => FingerprintDeviceInfo(
    platform: PlatformInfo.iosName,
    model: i.model,
    os: i.systemName,
    osVersion: i.systemVersion,
    hasTouch: true,
    touchPoints: shortestSide >= DeviceType.tabletThreshold
        ? _tabletTouchPoints
        : _phoneTouchPoints,
  );

  static FingerprintDeviceInfo _unknown() => const FingerprintDeviceInfo(
    platform: PlatformInfo.unknown,
    model: PlatformInfo.unknown,
    os: PlatformInfo.unknown,
    osVersion: '',
    hasTouch: false,
    touchPoints: 0,
  );
}
