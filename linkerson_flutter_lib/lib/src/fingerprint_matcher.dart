import 'package:linkerson_flutter_lib/src/core/error/error_handler.dart';
import 'package:linkerson_flutter_lib/src/core/utils/android_referrer.dart';
import 'package:linkerson_flutter_lib/src/core/utils/type_aliases.dart';
import 'package:linkerson_flutter_lib/src/datasource/links_remote_datasource.dart';
import 'package:linkerson_flutter_lib/src/model/fingerprint_request_model.dart';
import 'package:linkerson_flutter_lib/src/model/match_response.dart';

typedef FingerprintCollectorFn = Future<FingerprintRequestModel> Function();

class FingerprintMatcher {
  FingerprintMatcher({
    required FingerprintRemoteDatasource remoteDatasource,
    required FingerprintCollectorFn fingerprintCollector,
    required ReferrerCodeProvider referrerCodeProvider,
  }) : _remoteDatasource = remoteDatasource,
       _fingerprintCollector = fingerprintCollector,
       _referrerCodeProvider = referrerCodeProvider;

  final FingerprintRemoteDatasource _remoteDatasource;
  final FingerprintCollectorFn _fingerprintCollector;
  final ReferrerCodeProvider _referrerCodeProvider;

  FutureFailable<MatchResponse> match() async {
    final (referrerCode, fingerprint) = await (
      _referrerCodeProvider.getReferrerCode(),
      _fingerprintCollector(),
    ).wait;

    return safeCall(
      () => _remoteDatasource.submitFingerprint(
        fingerprint: fingerprint,
        referrerCode: referrerCode,
      ),
    );
  }
}
