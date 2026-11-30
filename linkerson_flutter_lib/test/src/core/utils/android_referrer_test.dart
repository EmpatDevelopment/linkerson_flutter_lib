import 'package:flutter_test/flutter_test.dart';
import 'package:linkerson_flutter_lib/src/core/utils/android_referrer.dart';

void main() {
  group('AndroidReferrer', () {
    test('returns null when platform is not Android', () async {
      final referrer = AndroidReferrer(
        isAndroidChecker: () => false,
        referrerFetcher: () async => 'referrer_code=abc',
      );

      final result = await referrer.getReferrerCode();

      expect(result, isNull);
    });

    test('extracts code from plain query string', () async {
      final referrer = AndroidReferrer(
        isAndroidChecker: () => true,
        referrerFetcher: () async => 'utm_source=test&referrer_code=abc123',
      );

      final result = await referrer.getReferrerCode();

      expect(result, 'abc123');
    });

    test('extracts code from encoded query string', () async {
      final referrer = AndroidReferrer(
        isAndroidChecker: () => true,
        referrerFetcher: () async => 'referrer_code%3Dencoded-42',
      );

      final result = await referrer.getReferrerCode();

      expect(result, 'encoded-42');
    });

    test('extracts code from URL query parameters', () async {
      final referrer = AndroidReferrer(
        isAndroidChecker: () => true,
        referrerFetcher: () async => 'https://host.tld/path?code=qwerty',
      );

      final result = await referrer.getReferrerCode();

      expect(result, 'qwerty');
    });

    test('returns decoded value when no known key is present', () async {
      final referrer = AndroidReferrer(
        isAndroidChecker: () => true,
        referrerFetcher: () async => 'utm_source%3Dads',
      );

      final result = await referrer.getReferrerCode();

      expect(result, isNull);
    });

    test('returns null on fetch exception', () async {
      final referrer = AndroidReferrer(
        isAndroidChecker: () => true,
        referrerFetcher: () async => throw StateError('boom'),
      );

      final result = await referrer.getReferrerCode();

      expect(result, isNull);
    });
  });
}
