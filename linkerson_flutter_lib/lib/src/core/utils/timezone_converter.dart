import 'package:flutter_timezone/flutter_timezone.dart';

class TimezoneConverter {
  static String convertToCanonicalTimezone(String timezone) {
    if (timezone == 'Europe/Kiev') {
      return 'Europe/Kyiv';
    }

    return timezone;
  }

  static Future<String> resolveTimezone(DateTime now) async {
    try {
      return FlutterTimezone.getLocalTimezone();
    } on Exception {
      return now.timeZoneName;
    }
  }
}
