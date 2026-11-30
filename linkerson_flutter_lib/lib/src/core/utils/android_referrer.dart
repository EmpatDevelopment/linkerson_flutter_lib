import 'dart:developer' as developer;

import 'package:linkerson_flutter_lib/src/core/utils/platform_info.dart';
import 'package:play_install_referrer/play_install_referrer.dart';

typedef InstallReferrerFetcher = Future<String?> Function();
typedef IsAndroidChecker = bool Function();

abstract class ReferrerCodeProvider {
  Future<String?> getReferrerCode();
}

class AndroidReferrer implements ReferrerCodeProvider {
  const AndroidReferrer({
    InstallReferrerFetcher? referrerFetcher,
    IsAndroidChecker? isAndroidChecker,
  }) : _referrerFetcher = referrerFetcher ?? _defaultReferrerFetcher,
       _isAndroidChecker = isAndroidChecker ?? _defaultIsAndroidChecker;

  static const List<String> _referrerCodeKeys = <String>[
    'referrer_code',
    'referrerCode',
    'code',
    'ref',
  ];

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

      final decodedValue = _decodeQueryComponent(rawValue);

      final fromDirectQuery = _extractCodeFromQuery(decodedValue);
      if (fromDirectQuery != null) {
        return fromDirectQuery;
      }

      final parsedUri = Uri.tryParse(decodedValue);
      if (parsedUri != null) {
        final fromUriQuery = _extractCodeFromMap(parsedUri.queryParameters);
        if (fromUriQuery != null) {
          return fromUriQuery;
        }
      }

      return null;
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

  static String _decodeQueryComponent(String value) {
    try {
      return Uri.decodeQueryComponent(value);
    } catch (error, stackTrace) {
      developer.log(
        'Failed to decode install referrer: $error',
        error: error,
        stackTrace: stackTrace,
        name: 'linkerson_flutter_lib',
      );
      return value;
    }
  }

  static String? _extractCodeFromQuery(String query) {
    final queryParameters = Uri(query: query).queryParameters;
    return _extractCodeFromMap(queryParameters);
  }

  static String? _extractCodeFromMap(Map<String, String> values) {
    for (final key in _referrerCodeKeys) {
      final value = values[key]?.trim();
      if (value != null && value.isNotEmpty) {
        return value;
      }
    }

    return null;
  }
}
