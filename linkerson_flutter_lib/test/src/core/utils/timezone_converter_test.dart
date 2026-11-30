import 'package:flutter_test/flutter_test.dart';
import 'package:linkerson_flutter_lib/src/core/utils/timezone_converter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('falls back to DateTime.timeZoneName when the platform call fails', () async {
    // No platform implementation is registered in unit tests, so the
    // flutter_timezone call throws and the fallback must be used.
    final now = DateTime(2026, 1, 1);
    expect(await TimezoneConverter.resolveTimezone(now), now.timeZoneName);
  });

  test('maps Europe/Kiev to Europe/Kyiv', () {
    expect(
      TimezoneConverter.convertToCanonicalTimezone('Europe/Kiev'),
      'Europe/Kyiv',
    );
  });
}
