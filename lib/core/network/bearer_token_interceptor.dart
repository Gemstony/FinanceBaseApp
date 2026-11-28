import 'package:dio/dio.dart';

import '../storage/token_storage.dart';

class BearerTokenInterceptor extends Interceptor {
  BearerTokenInterceptor({
    required TokenStorage storage,
    required String apiBaseUrl,
  }) : _tokenStorage = storage,
       _apiBaseUri = Uri.parse(apiBaseUrl);

  final TokenStorage _tokenStorage;
  final Uri _apiBaseUri;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final hasAuthorizationHeader = options.headers.keys.any(
      (key) => key.toLowerCase() == 'authorization',
    );
    final isApiRequest =
        options.uri.origin == _apiBaseUri.origin &&
        options.uri.path.startsWith(_apiBaseUri.path);

    if (!isApiRequest || hasAuthorizationHeader) {
      handler.next(options);
      return;
    }

    try {
      final token = await _tokenStorage.readToken();
      if (token != null && token.trim().isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      handler.next(options);
    } catch (error) {
      handler.reject(DioException(requestOptions: options, error: error));
    }
  }
}
