import 'package:equatable/equatable.dart';
import 'package:linkerson_flutter_lib/src/core/utils/json_map_helper.dart';

/// The deep link that opened the app, as resolved by `Linkerson.match`.
class MatchResponse extends Equatable {
  const MatchResponse({
    required this.payload,
    this.confidence,
    this.linkId,
    this.url,
  });

  static const String _utmPrefix = 'utm_';

  /// Confidence score of the fingerprint match, in the range [0.0, 1.0].
  ///
  /// `null` when the link was resolved from an incoming URL or identifier.
  final double? confidence;

  /// The payload stored on the link. `null` when there is no link to handle.
  final Map<String, dynamic>? payload;

  /// Short id of the matched link, e.g. `EK3IDE`.
  ///
  /// `null` when there is no link, or when the backend does not return it.
  final String? linkId;

  /// URL of the matched link, with the `utm_*` parameters of the click as its
  /// query string, e.g. `https://<domain>/l/EK3IDE?utm_source=creator`.
  ///
  /// On the first launch the backend builds it. On later launches it is the
  /// URL passed to `Linkerson.match`. `null` when neither is available.
  final String? url;

  factory MatchResponse.empty() => const MatchResponse(payload: null);

  factory MatchResponse.fromJson(Map<String, dynamic> json) {
    final source = requireJsonMapFromData(json);

    return MatchResponse(
      confidence: _parseConfidence(source['confidence']),
      payload: parseJsonPayload(source['payload']),
      linkId: _parseOptionalString(source['link_id']),
      url: _parseOptionalString(source['url']),
    );
  }

  /// The `utm_*` query parameters of [url], e.g. `{'utm_source': 'creator'}`.
  ///
  /// Empty when [url] is `null`, has no `utm_*` parameters or cannot be parsed.
  Map<String, String> get utmParameters {
    final value = url;
    if (value == null) return const {};

    try {
      final parameters = Uri.parse(value).queryParameters;
      return Map.unmodifiable({
        for (final MapEntry(:key, :value) in parameters.entries)
          if (key.startsWith(_utmPrefix)) key: value,
      });
    } on FormatException {
      return const {};
    } on ArgumentError {
      return const {};
    }
  }

  static double? _parseConfidence(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value);
      if (parsed != null) return parsed;
      throw const FormatException('Invalid confidence value in match response');
    }
    throw const FormatException('Invalid confidence type in match response');
  }

  /// Optional string fields: a missing, empty or non-string value is `null`,
  /// so a backend that does not send them never fails the match.
  static String? _parseOptionalString(dynamic value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  List<Object?> get props => [payload, confidence, linkId, url];
}
