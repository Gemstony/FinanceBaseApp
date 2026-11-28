import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/core/config/app_config.dart';
import 'package:financebaseapp/core/errors/api_exception.dart';
import 'package:financebaseapp/core/network/api_client.dart';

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
        'http://10.0.2.2:8000/api/v1/loans?page=2',
      );
      expect(capturedRequest?.queryParameters, {'page': 2});
      expect(capturedRequest?.headers['Accept'], 'application/json');
      expect(dio.options.connectTimeout, const Duration(seconds: 15));
      expect(dio.options.sendTimeout, const Duration(seconds: 15));
      expect(dio.options.receiveTimeout, const Duration(seconds: 15));
    },
  );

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

  test('maps unauthorized responses to a session-expired API error', () async {
    final dio = Dio();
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
    final client = ApiClient(config: config, dio: dio);

    await expectLater(
      client.get<void>('me'),
      throwsA(
        isA<ApiException>()
            .having((error) => error.type, 'type', ApiErrorType.unauthorized)
            .having((error) => error.statusCode, 'statusCode', 401),
      ),
    );
  });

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
