import 'dart:developer' as developer;

import 'package:linkerson_flutter_lib/src/core/utils/platform_info.dart';
import 'package:play_install_referrer/play_install_referrer.dart';

typedef InstallReferrerFetcher = Future<String?> Function();
typedef IsAndroidChecker = bool Function();

abstract class ReferrerCodeProvider {
  Future<String?> getReferrerCode();
}

/// Reads the Google Play install referrer for the direct (exact) match.
///
/// Linkerson puts one of two values into the Play Store `referrer`:
/// - the bare link id, e.g. `EK3IDE`;
/// - `link_id=EK3IDE&utm_source=…` when the clicked link has UTM parameters.
///
/// Play may return either form URL-encoded. The backend parses all of them, so
/// a Linkerson referrer is returned unchanged: decoding it here would corrupt
/// UTM values that contain an encoded `&` or `=`.
///
/// Any other referrer returns `null`. An organic install reports
/// `utm_source=google-play&utm_medium=organic`, and ad networks add their own
/// values. The backend answers a referrer it cannot resolve with "no match"
/// and does not fall back to the fingerprint, so such a value must not be sent.
class AndroidReferrer implements ReferrerCodeProvider {
  const AndroidReferrer({
    InstallReferrerFetcher? referrerFetcher,
    IsAndroidChecker? isAndroidChecker,
  }) : _referrerFetcher = referrerFetcher ?? _defaultReferrerFetcher,
       _isAndroidChecker = isAndroidChecker ?? _defaultIsAndroidChecker;

  static const String _linkIdParam = 'link_id';
  static const String _encodedEquals = '%3D';

  /// Link ids allowed by the backend: letters, digits, `_` and `-`.
  static final RegExp _linkIdPattern = RegExp(r'^[A-Za-z0-9_-]{1,255}$');

  final InstallReferrerFetcher _referrerFetcher;
  final IsAndroidChecker _isAndroidChecker;

  static bool _defaultIsAndroidChecker() => PlatformInfo.isAndroid;

  static Future<String?> _defaultReferrerFetcher() async {
    final details = await PlayInstallReferrer.installReferrer;
    return details.installReferrer;
  }

  @override
  Future<String?> getReferrerCode() async {
    if (!_isAndroidChecker()) {
      return null;
    }

    try {
      final rawValue = (await _referrerFetcher())?.trim();

      if (rawValue == null || rawValue.isEmpty) {
        return null;
      }

      return _isLinkersonReferrer(rawValue) ? rawValue : null;
    } catch (error, stackTrace) {
      developer.log(
        'Failed to fetch Android install referrer: $error',
        error: error,
        stackTrace: stackTrace,
        name: 'linkerson_flutter_lib',
      );

      return null;
    }
  }

  /// Mirrors how the backend reads the referrer: an encoded value is decoded
  /// once, a value without `=` is a bare link id, anything else is a query
  /// string that must carry a non-empty `link_id`.
  static bool _isLinkersonReferrer(String referrer) {
    var value = referrer;

    if (!value.contains('=') && value.contains(_encodedEquals)) {
      value = _decodeQueryComponent(value);
    }

    if (!value.contains('=')) {
      return _linkIdPattern.hasMatch(value);
    }

    final linkId = _queryParameters(value)[_linkIdParam]?.trim();
    return linkId != null && _linkIdPattern.hasMatch(linkId);
  }

  static String _decodeQueryComponent(String value) {
    try {
      return Uri.decodeQueryComponent(value);
    } on ArgumentError {
      return value;
    } on FormatException {
      return value;
    }
  }

  static Map<String, String> _queryParameters(String query) {
    try {
      return Uri.splitQueryString(query);
    } on ArgumentError {
      return const {};
    } on FormatException {
      return const {};
    }
  }
}
