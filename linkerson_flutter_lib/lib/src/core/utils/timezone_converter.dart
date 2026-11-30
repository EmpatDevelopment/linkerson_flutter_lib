import 'package:flutter_timezone/flutter_timezone.dart';

class TimezoneConverter {
  static String convertToCanonicalTimezone(String timezone) {
    if (timezone == 'Europe/Kiev') {
      return 'Europe/Kyiv';
    }

    return timezone;
  }

  /// Returns the device's IANA time zone, falling back to [now]'s
  /// abbreviation if the platform call fails.
  static Future<String> resolveTimezone(DateTime now) async {
    try {
      // flutter_timezone 4.x returns a String, 5.x a TimezoneInfo.
      // Both are supported so host apps can stay on either major.
      final Object timezone = await FlutterTimezone.getLocalTimezone();
      if (timezone is String) return timezone;
      return (timezone as dynamic).identifier as String;
    } catch (_) {
      return now.timeZoneName;
    }
  }
}
