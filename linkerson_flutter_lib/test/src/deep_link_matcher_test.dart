import 'package:flutter_test/flutter_test.dart';
import 'package:linkerson_flutter_lib/src/core/error/failures.dart';
import 'package:linkerson_flutter_lib/src/deep_link_matcher.dart';

import 'helpers/test_doubles.dart';

void main() {
  group('DeepLinkMatcher', () {
    test('getDeeplink returns payload response', () async {
      final remote = FakeRemoteDatasource();
      final matcher = DeepLinkMatcher(remoteDatasource: remote);

      final result = await matcher.getDeeplink(deepLinkIdentifier: 'link-1');

      expect(result.isRight(), isTrue);
      expect(remote.getDeeplinkCalls, 1);
      expect(remote.lastDeepLinkIdentifier, 'link-1');
      expect(
        result
            .getOrElse(() => throw StateError('missing payload'))
            .payload['payload'],
        'deeplink-payload',
      );
      expect(remote.postDeeplinkCalls, 0);
    });

    test('generateDeeplink returns ready deeplink response', () async {
      final remote = FakeRemoteDatasource();
      final matcher = DeepLinkMatcher(remoteDatasource: remote);

      final result = await matcher.generateDeeplink(
        '{"payload": "deeplink-payload"}',
      );

      expect(result.isRight(), isTrue);
      expect(remote.postDeeplinkCalls, 1);
      expect(remote.lastPayload, '{"payload": "deeplink-payload"}');
      expect(
        result.getOrElse(() => throw StateError('missing deeplink')).url,
        'https://example.com/deeplink',
      );
      expect(remote.getDeeplinkCalls, 0);
    });

    test('returns failure when deep link request throws', () async {
      final remote = FakeRemoteDatasource(
        deepLinkError: const LinkersonUnknownFailure(message: 'deep link failed'),
      );
      final matcher = DeepLinkMatcher(remoteDatasource: remote);

      final result = await matcher.getDeeplink(deepLinkIdentifier: 'link-1');

      expect(result.isLeft(), isTrue);
      expect(remote.getDeeplinkCalls, 1);
      expect(remote.postDeeplinkCalls, 0);
    });

    test('returns failure when generate deeplink request throws', () async {
      final remote = FakeRemoteDatasource(
        deepLinkError: const LinkersonUnknownFailure(message: 'deep link failed'),
      );
      final matcher = DeepLinkMatcher(remoteDatasource: remote);

      final result = await matcher.generateDeeplink(
        '{"payload": "deeplink-payload"}',
      );

      expect(result.isLeft(), isTrue);
      expect(remote.getDeeplinkCalls, 0);
      expect(remote.postDeeplinkCalls, 1);
    });
  });
}
