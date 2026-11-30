import 'package:flutter_test/flutter_test.dart';
import 'package:linkerson_flutter_lib/linkerson_flutter_lib.dart';

void main() {
  group('AppConfig', () {
    test('production points to linkerson.io', () {
      expect(AppConfig.production.apiBaseUrl, 'https://linkerson.io');
    });

    test('LinkersonConfig defaults to production', () {
      const config = LinkersonConfig(apiKey: 'test-key');
      expect(config.appConfig, AppConfig.production);
    });

    test('custom Config builds base url from host and scheme', () {
      const config = Config(apiHostName: 'localhost:8080', scheme: 'http');
      expect(config.apiBaseUrl, 'http://localhost:8080');
    });
  });
}
