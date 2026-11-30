import 'dart:ui' show PlatformDispatcher;
import 'package:linkerson_flutter_lib/src/core/utils/extensions.dart';
import 'package:linkerson_flutter_lib/src/core/utils/timezone_converter.dart';

class FingerprintTimeInfo {
  final String date;
  final String time;
  final String timezone;
  final String language;

  const FingerprintTimeInfo({
    required this.date,
    required this.time,
    required this.timezone,
    required this.language,
  });

  static Future<FingerprintTimeInfo> collect() async {
    final now = DateTime.now();
    final timezone = await TimezoneConverter.resolveTimezone(now);
    final locale = PlatformDispatcher.instance.locale;

    return FingerprintTimeInfo(
      date: now.toBaseDate(),
      time: now.toBaseTime(),
      timezone: TimezoneConverter.convertToCanonicalTimezone(timezone),
      language: locale.toLanguageTag(),
    );
  }
}
