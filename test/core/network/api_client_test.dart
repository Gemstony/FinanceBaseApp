import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/core/auth/auth_session.dart';
import 'package:financebaseapp/core/config/app_config.dart';
import 'package:financebaseapp/core/errors/api_exception.dart';
import 'package:financebaseapp/core/network/api_client.dart';
import 'package:financebaseapp/core/storage/token_storage.dart';

void main() {
  late AppConfig config;

  setUp(() {
    config = AppConfig.forEnvironment(AppEnvironment.development);
  });

  test(
    'sends relative API paths with JSON headers and query parameters',
    () async {
      final dio = Dio();
      RequestOptions? capturedRequest;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedRequest = options;
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: options,
                data: {'data': []},
              ),
            );
          },
        ),
      );
      final client = ApiClient(config: config, dio: dio);

      final response = await client.get<Map<String, dynamic>>(
        'loans',
        queryParameters: {'page': 2},
      );

      expect(response.data, {'data': []});
      expect(
        capturedRequest?.uri.toString(),
        'http://127.0.0.1:8000/api/v1/loans?page=2',
      );
      expect(capturedRequest?.queryParameters, {'page': 2});
      expect(capturedRequest?.headers['Accept'], 'application/json');
      expect(dio.options.connectTimeout, const Duration(seconds: 15));
      expect(dio.options.sendTimeout, const Duration(seconds: 15));
      expect(dio.options.receiveTimeout, const Duration(seconds: 15));
    },
  );

  test('resolves local and relative asset URLs against the API host', () {
    final localConfig = AppConfig.forEnvironment(
      AppEnvironment.development,
      apiBaseUrl: 'http://10.0.2.2:8080',
    );
    final client = ApiClient(config: localConfig);

    expect(
      client.resolveAssetUri('http://localhost/storage/customer.jpg'),
      Uri.parse('http://10.0.2.2:8080/storage/customer.jpg'),
    );
    expect(
      client.resolveAssetUri('/storage/customer.jpg'),
      Uri.parse('http://10.0.2.2:8080/storage/customer.jpg'),
    );
    expect(
      client.resolveAssetUri('https://cdn.example/customer.jpg'),
      Uri.parse('https://cdn.example/customer.jpg'),
    );
  });

  test(
    'converts validation responses to a centralized API exception',
    () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.badResponse,
                response: Response<Map<String, dynamic>>(
                  requestOptions: options,
                  statusCode: 422,
                  data: {
                    'message': 'The given data was invalid.',
                    'errors': {
                      'customer_number': ['The customer number is required.'],
                    },
                  },
                ),
              ),
            );
          },
        ),
      );
      final client = ApiClient(config: config, dio: dio);

      await expectLater(
        client.post<void>('auth/login', data: {'customer_number': ''}),
        throwsA(
          isA<ApiException>()
              .having((error) => error.type, 'type', ApiErrorType.validation)
              .having((error) => error.statusCode, 'statusCode', 422)
              .having(
                (error) => error.validationErrors['customer_number'],
                'customer_number errors',
                ['The customer number is required.'],
              ),
        ),
      );
    },
  );

  test('adds bearer tokens only to requests for the configured API', () async {
    final storage = _MemoryTokenStorage('issued-token');
    final dio = Dio();
    final client = ApiClient(config: config, dio: dio, tokenStorage: storage);
    final requests = <RequestOptions>[];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          handler.resolve(
            Response<dynamic>(requestOptions: options, statusCode: 200),
          );
        },
      ),
    );

    await client.get<void>('me');
    await client.get<void>('https://other.example/api/v1/me');

    expect(requests.first.headers['Authorization'], 'Bearer issued-token');
    expect(requests.last.headers.containsKey('Authorization'), isFalse);
    expect(storage.readCount, 1);
  });

  test('maps unauthorized responses to a session-expired API error', () async {
    final storage = _MemoryTokenStorage('expired-token');
    final session = AuthSession(tokenStorage: storage);
    await session.restoration;
    final dio = Dio();
    final client = ApiClient(
      config: config,
      dio: dio,
      tokenStorage: storage,
      onUnauthorized: session.expireSession,
    );
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.badResponse,
              response: Response<dynamic>(
                requestOptions: options,
                statusCode: 401,
              ),
            ),
          );
        },
      ),
    );

    await expectLater(
      client.get<void>('me'),
      throwsA(
        isA<ApiException>()
            .having((error) => error.type, 'type', ApiErrorType.unauthorized)
            .having((error) => error.statusCode, 'statusCode', 401),
      ),
    );
    expect(session.isAuthenticated, isFalse);
    expect(storage.token, isNull);
    session.dispose();
  });

  test('clears an invalid stored token during session restoration', () async {
    final storage = _MemoryTokenStorage('expired-token');
    late AuthSession session;
    final dio = Dio();
    final client = ApiClient(
      config: config,
      dio: dio,
      tokenStorage: storage,
      onUnauthorized: () => session.expireSession(),
    );
    session = AuthSession(
      tokenStorage: storage,
      validateAccessToken: () async {
        await client.get<void>('me');
      },
    );
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.badResponse,
              response: Response<dynamic>(
                requestOptions: options,
                statusCode: 401,
              ),
            ),
          );
        },
      ),
    );

    await session.restoration;

    expect(session.isReady, isTrue);
    expect(session.isAuthenticated, isFalse);
    expect(storage.token, isNull);
    session.dispose();
  });

  test('restores and validates a returning customer session', () async {
    final storage = _MemoryTokenStorage('valid-token');
    final dio = Dio();
    final client = ApiClient(config: config, dio: dio, tokenStorage: storage);
    RequestOptions? request;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          request = options;
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: options,
              data: {
                'success': true,
                'data': {'customer': {}},
              },
            ),
          );
        },
      ),
    );
    final session = AuthSession(
      tokenStorage: storage,
      validateAccessToken: () async {
        await client.get<void>('me');
      },
    );

    await session.restoration;

    expect(session.isReady, isTrue);
    expect(session.isAuthenticated, isTrue);
    expect(request?.headers['Authorization'], 'Bearer valid-token');
    expect(storage.token, 'valid-token');
    session.dispose();
  });

  test(
    'clears the stored token on unauthorized responses without a callback',
    () async {
      final storage = _MemoryTokenStorage('issued-token');
      final dio = Dio();
      final client = ApiClient(config: config, dio: dio, tokenStorage: storage);
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.badResponse,
                response: Response<dynamic>(
                  requestOptions: options,
                  statusCode: 401,
                ),
              ),
            );
          },
        ),
      );

      await expectLater(client.get<void>('me'), throwsA(isA<ApiException>()));

      expect(storage.token, isNull);
    },
  );

  test(
    'converts connection failures without exposing low-level details',
    () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.connectionError,
                message: 'private network detail',
              ),
            );
          },
        ),
      );
      final client = ApiClient(config: config, dio: dio);

      await expectLater(
        client.get<void>('me'),
        throwsA(
          isA<ApiException>()
              .having((error) => error.type, 'type', ApiErrorType.network)
              .having(
                (error) => error.message,
                'message',
                'Unable to connect. Check your internet connection.',
              ),
        ),
      );
    },
  );
}

class _MemoryTokenStorage implements TokenStorage {
  _MemoryTokenStorage(this.token);

  String? token;
  int readCount = 0;

  @override
  Future<void> deleteToken() async {
    token = null;
  }

  @override
  Future<String?> readToken() async {
    readCount++;
    return token;
  }

  @override
  Future<void> writeToken(String token) async {
    this.token = token;
  }
}
