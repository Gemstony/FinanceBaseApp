import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/core/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('defaults to the Chrome localhost development API', () {
      final config = AppConfig.fromEnvironment();

      expect(config.environment, AppEnvironment.development);
      expect(config.apiBaseUrl, 'http://127.0.0.1:8000/api/v1/');
    });

    test('accepts a host-root override and appends the API path', () {
      final config = AppConfig.fromEnvironment(
        environment: 'development',
        apiBaseUrl: 'http://127.0.0.1:9000',
      );

      expect(config.environment, AppEnvironment.development);
      expect(config.apiBaseUrl, 'http://127.0.0.1:9000/api/v1/');
    });

    test('preserves an explicitly supplied API path', () {
      final config = AppConfig.fromEnvironment(
        environment: 'development',
        apiBaseUrl: 'http://localhost:8000/api/v1',
      );

      expect(config.apiBaseUrl, 'http://localhost:8000/api/v1/');
    });

    test('requires an HTTPS API URL for production', () {
      expect(
        () => AppConfig.forEnvironment(AppEnvironment.production),
        throwsArgumentError,
      );
      expect(
        () => AppConfig.forEnvironment(
          AppEnvironment.production,
          apiBaseUrl: 'http://api.example.test/api/v1/',
        ),
        throwsArgumentError,
      );

      final config = AppConfig.forEnvironment(
        AppEnvironment.production,
        apiBaseUrl: 'https://api.example.test',
      );
      expect(config.environment, AppEnvironment.production);
      expect(config.apiBaseUrl, 'https://api.example.test/api/v1/');
    });

    test('rejects unsupported environments and API paths', () {
      expect(
        () => AppConfig.fromEnvironment(environment: 'staging'),
        throwsArgumentError,
      );
      expect(
        () => AppConfig.forEnvironment(
          AppEnvironment.development,
          apiBaseUrl: 'http://localhost:8000/custom/',
        ),
        throwsArgumentError,
      );
    });
  });
}
