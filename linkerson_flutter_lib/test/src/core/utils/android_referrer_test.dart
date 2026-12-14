import 'package:flutter_test/flutter_test.dart';
import 'package:linkerson_flutter_lib/src/core/utils/android_referrer.dart';

void main() {
  Future<String?> referrerCodeFor(String? rawReferrer) {
    final referrer = AndroidReferrer(
      isAndroidChecker: () => true,
      referrerFetcher: () async => rawReferrer,
    );
    return referrer.getReferrerCode();
  }

  group('AndroidReferrer', () {
    test('returns null when platform is not Android', () async {
      final referrer = AndroidReferrer(
        isAndroidChecker: () => false,
        referrerFetcher: () async => 'EK3IDE',
      );

      final result = await referrer.getReferrerCode();

      expect(result, isNull);
    });

    group('sends a Linkerson referrer unchanged', () {
      test('bare link id', () async {
        expect(await referrerCodeFor('EK3IDE'), 'EK3IDE');
      });

      test('link id with UTM parameters', () async {
        const referrer = 'link_id=EK3IDE&utm_source=creator&utm_campaign=launch';

        expect(await referrerCodeFor(referrer), referrer);
      });

      test('URL-encoded link id with UTM parameters is not decoded', () async {
        const referrer = 'link_id%3DEK3IDE%26utm_source%3Dcreator';

        expect(await referrerCodeFor(referrer), referrer);
      });

      test('a UTM value with an encoded ampersand keeps its encoding', () async {
        const referrer = 'link_id=EK3IDE&utm_campaign=black%26white';

        expect(await referrerCodeFor(referrer), referrer);
      });

      test('trims surrounding whitespace', () async {
        expect(await referrerCodeFor('  EK3IDE \n'), 'EK3IDE');
      });
    });

    group('does not send a referrer the backend cannot resolve', () {
      test('organic Play install', () async {
        expect(
          await referrerCodeFor('utm_source=google-play&utm_medium=organic'),
          isNull,
        );
      });

      test('ad network referrer without a link id', () async {
        expect(
          await referrerCodeFor('gclid=Cj0KCQ&utm_source=google&utm_medium=cpc'),
          isNull,
        );
      });

      test('encoded referrer without a link id', () async {
        expect(
          await referrerCodeFor('utm_source%3Dgoogle-play%26utm_medium%3Dorganic'),
          isNull,
        );
      });

      test('empty link id', () async {
        expect(await referrerCodeFor('link_id=&utm_source=creator'), isNull);
      });

      test('value that is not a link id', () async {
        expect(await referrerCodeFor('(not set)'), isNull);
      });

      test('empty referrer', () async {
        expect(await referrerCodeFor('   '), isNull);
        expect(await referrerCodeFor(null), isNull);
      });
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
