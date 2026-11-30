import 'package:flutter_test/flutter_test.dart';
import 'package:linkerson_flutter_lib/src/core/error/failures.dart';
import 'package:linkerson_flutter_lib/src/fingerprint_matcher.dart';

import 'helpers/test_doubles.dart';

void main() {
  group('FingerprintMatcher', () {
    test('submits fingerprint with referrer code', () async {
      final remote = FakeRemoteDatasource();
      final matcher = FingerprintMatcher(
        remoteDatasource: remote,
        fingerprintCollector: () async => sampleFingerprint(),
        referrerCodeProvider: const FakeReferrerCodeProvider('ref-1'),
      );

      final result = await matcher.match();

      expect(result.isRight(), isTrue);
      expect(remote.submitFingerprintCalls, 1);
      expect(remote.lastReferrerCode, 'ref-1');
      expect(remote.getDeeplinkCalls, 0);
      expect(remote.postDeeplinkCalls, 0);
    });

    test('returns failure when fingerprint request throws', () async {
      final remote = FakeRemoteDatasource(
        fingerprintError: const LinkersonNetworkFailure(),
      );
      final matcher = FingerprintMatcher(
        remoteDatasource: remote,
        fingerprintCollector: () async => sampleFingerprint(),
        referrerCodeProvider: const FakeReferrerCodeProvider(null),
      );

      final result = await matcher.match();

      expect(result.isLeft(), isTrue);
      expect(remote.submitFingerprintCalls, 1);
    });
  });
}
