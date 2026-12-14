import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:linkerson_flutter_lib/src/core/network/dio_factory.dart';
import 'package:linkerson_flutter_lib/src/core/utils/android_referrer.dart';
import 'package:linkerson_flutter_lib/src/core/utils/link_extractor.dart';
import 'package:linkerson_flutter_lib/src/core/utils/type_aliases.dart';
import 'package:linkerson_flutter_lib/src/deep_link_matcher.dart';
import 'package:linkerson_flutter_lib/src/datasource/links_local_datasource.dart';
import 'package:linkerson_flutter_lib/src/datasource/links_remote_datasource.dart';
import 'package:linkerson_flutter_lib/src/fingerprint/fingerprint_collector.dart';
import 'package:linkerson_flutter_lib/src/fingerprint_matcher.dart';
import 'package:linkerson_flutter_lib/src/linkerson_config.dart';
import 'package:linkerson_flutter_lib/src/model/deeplink_payload_response.dart';
import 'package:linkerson_flutter_lib/src/model/deeplink_response.dart';
import 'package:linkerson_flutter_lib/src/model/generate_deeplink_request.dart';
import 'package:linkerson_flutter_lib/src/model/link_metadata.dart';
import 'package:linkerson_flutter_lib/src/model/match_response.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Linkerson {
  Linkerson._({
    required this.config,
    LinksRemoteDatasource? remoteDatasource,
    LinksLocalDatasource? localDatasource,
    Future<SharedPreferences>? sharedPreferences,
    FingerprintCollectorFn? fingerprintCollector,
    ReferrerCodeProvider? referrerCodeProvider,
  }) {
    _localDatasource =
        localDatasource ??
        LinksLocalDatasourceImpl(
          sharedPrefs: sharedPreferences ?? SharedPreferences.getInstance(),
          secureStorage: const FlutterSecureStorage(
            aOptions: AndroidOptions.defaultOptions,
          ),
        );

    final remote =
        remoteDatasource ??
        LinksRemoteDatasourceImpl(
          dio: DioFactory.buildLinkersonDio(
            config: config,
            deviceId: _localDatasource.getOrCreateDeviceId(),
          ),
        );

    _fingerprintMatcher = FingerprintMatcher(
      remoteDatasource: remote,
      fingerprintCollector: fingerprintCollector ?? collectFingerprint,
      referrerCodeProvider: referrerCodeProvider ?? const AndroidReferrer(),
    );

    _deepLinkMatcher = DeepLinkMatcher(remoteDatasource: remote);
  }

  final LinkersonConfig config;
  late final LinksLocalDatasource _localDatasource;
  late final FingerprintMatcher _fingerprintMatcher;
  late final DeepLinkMatcher _deepLinkMatcher;

  static Linkerson create({
    required LinkersonConfig config,
    LinksRemoteDatasource? remoteDatasource,
    LinksLocalDatasource? localDatasource,
    Future<SharedPreferences>? sharedPreferences,
    FingerprintCollectorFn? fingerprintCollector,
    ReferrerCodeProvider? referrerCodeProvider,
  }) {
    return Linkerson._(
      config: config,
      remoteDatasource: remoteDatasource,
      localDatasource: localDatasource,
      sharedPreferences: sharedPreferences,
      fingerprintCollector: fingerprintCollector,
      referrerCodeProvider: referrerCodeProvider,
    );
  }

  /// Collects a device fingerprint and sends it to the matching API.
  ///
  /// On Android, retrieves the install referrer code and includes it in the request.
  ///
  /// Use this directly only when you need fingerprint matching without deep link
  /// resolution (e.g. the app has no deep link integration).
  /// For the full first-launch + deep link flow, prefer [match].
  FutureFailable<MatchResponse> matchFingerprint() => _fingerprintMatcher.match();

  /// Fetches the payload associated with a deep link identifier.
  ///
  /// Use this directly only when you already have a [deepLinkIdentifier] and
  /// do not need the combined first-launch fingerprint flow. Prefer [match]
  /// for the standard integration.
  FutureFailable<DeeplinkPayloadResponse> getDeepLink({
    required String deepLinkIdentifier,
  }) => _deepLinkMatcher.getDeeplink(deepLinkIdentifier: deepLinkIdentifier);

  /// Generates a new deep link with the given [payload].
  ///
  /// Returns a [DeeplinkResponse] containing the generated URL and its link ID.
  FutureFailable<DeeplinkResponse> generateDeepLink({
    required Map<String, dynamic> payload,
    LinkMetadata? metadata,
  }) {
    final request = GenerateDeeplinkRequest(
      payloadJson: payload,
      metadata: metadata,
    );
    return _deepLinkMatcher.generateDeeplink(request.toJsonString());
  }

  /// Main entry point for matching.
  ///
  /// - First launch: sends a device fingerprint to the backend. First launch is
  ///   always marked as completed regardless of the result, so subsequent
  ///   launches use deep link matching instead of fingerprint.
  ///   * If the backend finds the link — its response is returned as is:
  ///     payload, confidence, link id and the link URL with the `utm_*`
  ///     parameters of the click.
  ///   * If the backend returns an error — the failure is propagated.
  ///
  /// - Subsequent launches: resolves the payload via a deep link identifier.
  ///   [url] takes precedence over [deepLinkIdentifier] when both are provided.
  ///   The response carries the resolved link id, and [url] when the id was
  ///   taken from it.
  ///   Returns [MatchResponse.empty] when no deep link source is available.
  ///
  /// [url] — a URL containing the deep link identifier, either as a query
  /// parameter (`?link_id=d8n6Ba`) or as the last path segment (`/d8n6Ba`).
  ///
  /// [deepLinkIdentifier] — the raw deep link identifier. Ignored when [url]
  /// is provided and contains a valid identifier.
  FutureFailable<MatchResponse> match({
    String? deepLinkIdentifier,
    String? url,
  }) async {
    final isFirst = await _localDatasource.isFirstLaunch();

    if (isFirst) {
      return _handleFirstLaunchMatch();
    } else {
      return _handleDeepLinkMatch(
        url: url,
        deepLinkIdentifier: deepLinkIdentifier,
      );
    }
  }

  /// Handles the first launch flow:
  ///
  /// Regardless of the result (success or failure), marks first launch as completed.
  /// If the fingerprint match fails, the next app launch will use deep link flow (not fingerprint),
  /// because the app is no longer considered "first launch" and deferred deep link/referrer is not needed.
  FutureFailable<MatchResponse> _handleFirstLaunchMatch() async {
    final result = await _fingerprintMatcher.match();

    await _localDatasource.markFirstLaunchCompleted();

    // Returned as is: rebuilding it would drop confidence, linkId and url.
    return result;
  }

  FutureFailable<MatchResponse> _handleDeepLinkMatch({
    String? url,
    String? deepLinkIdentifier,
  }) async {
    final identifierFromUrl = url != null
        ? LinkExtractor.extractDeepLinkIdentifier(url)
        : null;
    final resolvedDeepLinkIdentifier = identifierFromUrl ?? deepLinkIdentifier;

    if (resolvedDeepLinkIdentifier == null) {
      return Right(MatchResponse.empty());
    }

    final deeplinkResult = await _deepLinkMatcher.getDeeplink(
      deepLinkIdentifier: resolvedDeepLinkIdentifier,
    );

    return deeplinkResult.fold(
      Left.new,
      (deeplinkPayload) => Right(
        MatchResponse(
          payload: deeplinkPayload.payload,
          linkId: resolvedDeepLinkIdentifier,
          // The URL belongs to the link only when the id came from it.
          url: identifierFromUrl != null ? url : null,
        ),
      ),
    );
  }
}
