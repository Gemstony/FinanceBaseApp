enum AppEnvironment { development, production }

class AppConfig {
  const AppConfig._({required this.environment, required this.apiBaseUrl});

  static const developmentApiBaseUrl = 'http://10.0.2.2:8000/api/v1/';

  final AppEnvironment environment;
  final String apiBaseUrl;

  factory AppConfig.fromEnvironment({
    String environment = const String.fromEnvironment(
      'APP_ENV',
      defaultValue: 'development',
    ),
    String apiBaseUrl = const String.fromEnvironment('API_BASE_URL'),
  }) {
    final selectedEnvironment = switch (environment) {
      'development' => AppEnvironment.development,
      'production' => AppEnvironment.production,
      _ => throw ArgumentError.value(
        environment,
        'APP_ENV',
        'Expected "development" or "production".',
      ),
    };

    return AppConfig.forEnvironment(
      selectedEnvironment,
      apiBaseUrl: apiBaseUrl.isEmpty ? null : apiBaseUrl,
    );
  }

  factory AppConfig.forEnvironment(
    AppEnvironment environment, {
    String? apiBaseUrl,
  }) {
    final configuredUrl =
        apiBaseUrl ??
        switch (environment) {
          AppEnvironment.development => developmentApiBaseUrl,
          AppEnvironment.production => throw ArgumentError(
            'API_BASE_URL must be set for production.',
          ),
        };
    final uri = Uri.tryParse(configuredUrl);

    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw ArgumentError.value(
        configuredUrl,
        'API_BASE_URL',
        'Expected an absolute API URL without credentials, query, or fragment.',
      );
    }

    if (environment == AppEnvironment.production && uri.scheme != 'https') {
      throw ArgumentError.value(
        configuredUrl,
        'API_BASE_URL',
        'Production API URLs must use HTTPS.',
      );
    }

    if (environment == AppEnvironment.development &&
        uri.scheme != 'http' &&
        uri.scheme != 'https') {
      throw ArgumentError.value(
        configuredUrl,
        'API_BASE_URL',
        'Development API URLs must use HTTP or HTTPS.',
      );
    }

    final normalizedPath = uri.path.replaceFirst(RegExp(r'/+$'), '');
    if (!normalizedPath.endsWith('/api/v1')) {
      throw ArgumentError.value(
        configuredUrl,
        'API_BASE_URL',
        'The URL must include the /api/v1 path.',
      );
    }

    return AppConfig._(
      environment: environment,
      apiBaseUrl: uri.replace(path: '$normalizedPath/').toString(),
    );
  }
}
