import 'package:flutter_test/flutter_test.dart';
import 'package:linkerson_flutter_lib/src/model/match_response.dart';

void main() {
  group('MatchResponse.fromJson', () {
    test('reads link_id and url next to payload and confidence', () {
      final response = MatchResponse.fromJson(const {
        'data': {
          'confidence': 0.9252,
          'payload': {'type': 'pick'},
          'link_id': 'EK3IDE',
          'url': 'https://predict.linkerson.io/l/EK3IDE?utm_source=creator',
        },
      });

      expect(
        response,
        const MatchResponse(
          confidence: 0.9252,
          payload: {'type': 'pick'},
          linkId: 'EK3IDE',
          url: 'https://predict.linkerson.io/l/EK3IDE?utm_source=creator',
        ),
      );
    });

    test('leaves link_id and url null when the backend does not send them', () {
      final response = MatchResponse.fromJson(const {
        'data': {
          'confidence': 0.5,
          'payload': {'type': 'pick'},
        },
      });

      expect(response.linkId, isNull);
      expect(response.url, isNull);
      expect(response.payload, {'type': 'pick'});
    });

    test('treats empty or non-string link_id and url as missing', () {
      final response = MatchResponse.fromJson(const {
        'data': {'payload': null, 'link_id': '', 'url': 42},
      });

      expect(response.linkId, isNull);
      expect(response.url, isNull);
    });
  });

  group('MatchResponse.utmParameters', () {
    test('returns only the utm_* parameters of url', () {
      const response = MatchResponse(
        payload: null,
        url:
            'https://predict.linkerson.io/l/EK3IDE'
            '?utm_source=creator&utm_campaign=black%26white&ref=partner',
      );

      expect(response.utmParameters, {
        'utm_source': 'creator',
        'utm_campaign': 'black&white',
      });
    });

    test('is empty when url has no query', () {
      const response = MatchResponse(
        payload: null,
        url: 'https://predict.linkerson.io/l/EK3IDE',
      );

      expect(response.utmParameters, isEmpty);
    });

    test('is empty when there is no url', () {
      expect(MatchResponse.empty().utmParameters, isEmpty);
    });

    test('is empty when url cannot be parsed', () {
      const response = MatchResponse(payload: null, url: 'https://[broken');

      expect(response.utmParameters, isEmpty);
    });

    test('works for custom scheme URLs', () {
      const response = MatchResponse(
        payload: null,
        url: 'myapp://open/EK3IDE?utm_medium=social',
      );

      expect(response.utmParameters, {'utm_medium': 'social'});
    });
  });
}
