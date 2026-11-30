import 'dart:io';

enum DeviceType {
  mobile('mobile'),
  tablet('tablet'),
  other('other');

  final String value;
  const DeviceType(this.value);

  static const double tabletThreshold = 600;

  static DeviceType from(double shortestSide) {
    if (!Platform.isAndroid && !Platform.isIOS) return DeviceType.other;
    return shortestSide >= tabletThreshold ? DeviceType.tablet : DeviceType.mobile;
  }
}
