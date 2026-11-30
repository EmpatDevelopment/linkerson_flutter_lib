import 'dart:io';

enum PlatformType {
  android,
  ios,
  unknown,
}

class PlatformInfo {
  PlatformInfo._();

  static const String androidName = 'android';
  static const String iosName = 'ios';
  static const String unknown = 'unknown';

  static int get cpuCoreCount => Platform.numberOfProcessors;
  static String get currentPlatform => Platform.operatingSystem;
  static bool get isAndroid => Platform.isAndroid;
  static bool get isIOS => Platform.isIOS;

  static PlatformType get currentPlatformType {
    if (isAndroid) {
      return PlatformType.android;
    }

    if (isIOS) {
      return PlatformType.ios;
    }

    return PlatformType.unknown;
  }

  static PlatformType platformTypeFromName(String platformName) {
    if (platformName == androidName) {
      return PlatformType.android;
    }

    if (platformName == iosName) {
      return PlatformType.ios;
    }

    return PlatformType.unknown;
  }
}
