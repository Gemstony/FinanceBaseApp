import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../errors/api_exception.dart';
import '../storage/token_storage.dart';
import 'bearer_token_interceptor.dart';

class ApiClient {
  ApiClient({
    required AppConfig config,
    Dio? dio,
    TokenStorage? tokenStorage,
    this.onUnauthorized,
  }) : _dio = dio ?? Dio(),
       _tokenStorage = tokenStorage {
    _dio.options = BaseOptions(
      baseUrl: config.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: const {'Accept': 'application/json'},
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
    );

    if (tokenStorage != null) {
      _dio.interceptors.add(
        BearerTokenInterceptor(
          storage: tokenStorage,
          apiBaseUrl: config.apiBaseUrl,
        ),
      );
    }
  }

  final Dio _dio;
  final Future<void> Function()? onUnauthorized;
  final TokenStorage? _tokenStorage;

  Uri resolveAssetUri(String value) {
    final asset = Uri.parse(value);
    final base = Uri.parse(_dio.options.baseUrl);
    final isLoopback = const {
      'localhost',
      '127.0.0.1',
      '0.0.0.0',
    }.contains(asset.host);

    if (!asset.hasScheme || !asset.hasAuthority || isLoopback) {
      return base.replace(
        path: asset.path.startsWith('/') ? asset.path : '/${asset.path}',
        query: asset.hasQuery ? asset.query : null,
        fragment: asset.hasFragment ? asset.fragment : null,
      );
    }

    return asset;
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _send(
      () => _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      ),
    );
  }

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) {
    return _send(
      () => _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
      ),
    );
  }

  Future<Response<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _send(
      () => _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      ),
    );
  }

  Future<Response<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _send(
      () => _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      ),
    );
  }

  Future<Response<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _send(
      () => _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      ),
    );
  }

  Future<Response<T>> _send<T>(Future<Response<T>> Function() request) async {
    try {
      return await request();
    } on DioException catch (exception) {
      if (exception.response?.statusCode == 401 &&
          (onUnauthorized != null || _tokenStorage != null)) {
        try {
          if (onUnauthorized != null) {
            await onUnauthorized!();
          } else {
            await _tokenStorage?.deleteToken();
          }
        } catch (_) {
          // Keep returning the original API error if local cleanup also fails.
        }
      }
      throw ApiException.fromDioException(exception);
    }
  }
}
