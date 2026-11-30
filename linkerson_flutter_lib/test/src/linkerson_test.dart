import 'package:flutter_test/flutter_test.dart';
import 'package:linkerson_flutter_lib/src/core/error/failures.dart';
import 'package:linkerson_flutter_lib/src/linkerson.dart';
import 'package:linkerson_flutter_lib/src/linkerson_config.dart';
import 'package:linkerson_flutter_lib/src/model/match_response.dart';

import 'helpers/test_doubles.dart';

void main() {
  group('Linkerson.match', () {
    test('on first launch sends fingerprint and marks launch completed', () async {
      final remote = FakeRemoteDatasource();
      final local = FakeLocalDatasource(isFirstLaunchValue: true);

      final linkerson = Linkerson.create(
        config: const LinkersonConfig(apiKey: 'test-key'),
        remoteDatasource: remote,
        localDatasource: local,
        referrerCodeProvider: const FakeReferrerCodeProvider('ref-code'),
        fingerprintCollector: () async => sampleFingerprint(),
      );

      final result = await linkerson.match();

      expect(result.isRight(), isTrue);
      expect(local.markCompletedCalls, 1);
      expect(remote.submitFingerprintCalls, 1);
      expect(remote.lastReferrerCode, 'ref-code');
      expect(remote.getDeeplinkCalls, 0);
      expect(remote.postDeeplinkCalls, 0);
    });

    test(
      'on fingerprint failure marks first launch completed and returns failure',
      () async {
        final remote = FakeRemoteDatasource(
          fingerprintError: const LinkersonNetworkFailure(),
        );
        final local = FakeLocalDatasource(isFirstLaunchValue: true);

        final linkerson = Linkerson.create(
          config: const LinkersonConfig(apiKey: 'test-key'),
          remoteDatasource: remote,
          localDatasource: local,
          referrerCodeProvider: const FakeReferrerCodeProvider(null),
          fingerprintCollector: () async => sampleFingerprint(),
        );

        final result = await linkerson.match();

        expect(result.isLeft(), isTrue);
        expect(local.markCompletedCalls, 1);
        expect(remote.submitFingerprintCalls, 1);
      },
    );

    test(
      'on non-first launch uses link_id from url over provided identifier',
      () async {
        final remote = FakeRemoteDatasource();
        final local = FakeLocalDatasource(isFirstLaunchValue: false);

        final linkerson = Linkerson.create(
          config: const LinkersonConfig(apiKey: 'test-key'),
          remoteDatasource: remote,
          localDatasource: local,
        );

        // url має пріоритет над deepLinkIdentifier
        final result = await linkerson.match(
          url: 'https://example.com/?link_id=url-value',
          deepLinkIdentifier: 'fallback-id',
        );

        expect(result.isRight(), isTrue);
        expect(local.markCompletedCalls, 0);
        expect(remote.submitFingerprintCalls, 0);
        expect(remote.getDeeplinkCalls, 1);
        expect(remote.postDeeplinkCalls, 0);
        expect(remote.lastDeepLinkIdentifier, 'url-value'); // url взяв пріоритет
      },
    );

    test('on non-first launch returns empty when no deep link source', () async {
      final remote = FakeRemoteDatasource();
      final local = FakeLocalDatasource(isFirstLaunchValue: false);

      final linkerson = Linkerson.create(
        config: const LinkersonConfig(apiKey: 'test-key'),
        remoteDatasource: remote,
        localDatasource: local,
      );

      final result = await linkerson.match();

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(MatchResponse.empty), MatchResponse.empty());
      expect(remote.getDeeplinkCalls, 0);
      expect(remote.postDeeplinkCalls, 0);
      expect(remote.submitFingerprintCalls, 0);
    });

    test(
      'on non-first launch returns failure when deep link request fails',
      () async {
        final remote = FakeRemoteDatasource(
          deepLinkError: const LinkersonUnknownFailure(message: 'deep link failed'),
        );
        final local = FakeLocalDatasource(isFirstLaunchValue: false);

        final linkerson = Linkerson.create(
          config: const LinkersonConfig(apiKey: 'test-key'),
          remoteDatasource: remote,
          localDatasource: local,
        );

        final result = await linkerson.match(deepLinkIdentifier: 'link-123');

        expect(result.isLeft(), isTrue);
        expect(remote.getDeeplinkCalls, 1);
        expect(remote.postDeeplinkCalls, 0);
        expect(remote.lastDeepLinkIdentifier, 'link-123');
        expect(remote.submitFingerprintCalls, 0);
      },
    );
  });
}
