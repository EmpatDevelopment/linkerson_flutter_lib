import 'package:equatable/equatable.dart';
import 'package:linkerson_flutter_lib/src/core/utils/json_map_helper.dart';

class MatchResponse extends Equatable {
  const MatchResponse({
    required this.payload,
    this.confidence,
  });

  /// Confidence score of the fingerprint match, in the range [0.0, 1.0].
  final double? confidence;
  final Map<String, dynamic>? payload;

  factory MatchResponse.empty() => const MatchResponse(payload: null);

  factory MatchResponse.fromJson(Map<String, dynamic> json) {
    final source = requireJsonMapFromData(json);

    return MatchResponse(
      confidence: _parseConfidence(source['confidence']),
      payload: parseJsonPayload(source['payload']),
    );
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

  @override
  List<Object?> get props => [payload, confidence];
}
