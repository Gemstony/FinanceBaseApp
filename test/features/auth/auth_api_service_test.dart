import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/core/config/app_config.dart';
import 'package:financebaseapp/core/errors/api_exception.dart';
import 'package:financebaseapp/core/network/api_client.dart';
import 'package:financebaseapp/features/auth/data/auth_api_service.dart';
import 'package:financebaseapp/features/auth/data/password_reset_flow.dart';

void main() {
  late Dio dio;
  late AuthApiService authApi;

  setUp(() {
    dio = Dio();
    authApi = AuthApiService(
      apiClient: ApiClient(
        config: AppConfig.forEnvironment(AppEnvironment.development),
        dio: dio,
      ),
    );
  });

  test(
    'login posts customer credentials and returns the access token',
    () async {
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
                  'data': {'access_token': 'access-token'},
                  'message': 'Login successful.',
                },
              ),
            );
          },
        ),
      );

      final token = await authApi.login(
        customerNumber: 'FB-123',
        password: 'StrongPass1',
      );

      expect(token, 'access-token');
      expect(request?.uri.path, '/api/v1/auth/login');
      expect(request?.data, {
        'customer_number': 'FB-123',
        'password': 'StrongPass1',
      });
    },
  );

  test('login presents a safe message for invalid credentials', () async {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.badResponse,
              response: Response<Map<String, dynamic>>(
                requestOptions: options,
                statusCode: 401,
                data: {
                  'success': false,
                  'message': 'The provided credentials are invalid.',
                },
              ),
            ),
          );
        },
      ),
    );

    await expectLater(
      authApi.login(customerNumber: 'FB-123', password: 'incorrect'),
      throwsA(
        isA<ApiException>().having(
          (exception) => exception.message,
          'message',
          'Customer number or password is incorrect.',
        ),
      ),
    );
  });

  test(
    'registration uses the backend endpoints and requires a valid token',
    () async {
      final requests = <RequestOptions>[];
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options);
            final data = switch (options.uri.path) {
              '/api/v1/auth/register/start' => {
                'success': true,
                'data': {'expires_in': 600},
                'message': 'A verification code was sent.',
              },
              '/api/v1/auth/register/verify' => {
                'success': true,
                'data': {'registration_token': 'b' * 64},
                'message': 'Verification successful.',
              },
              '/api/v1/auth/register/complete' => {
                'success': true,
                'data': {'access_token': 'registered-token'},
                'message': 'Mobile registration completed.',
              },
              _ => throw StateError('Unexpected endpoint: ${options.uri.path}'),
            };
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: options,
                data: data,
              ),
            );
          },
        ),
      );

      final start = await authApi.startRegistration('FB-123');
      final registrationToken = await authApi.verifyRegistration(
        customerNumber: 'FB-123',
        otp: '123456',
      );
      final accessToken = await authApi.completeRegistration(
        registrationToken: registrationToken,
        password: 'StrongPass1',
        passwordConfirmation: 'StrongPass1',
      );

      expect(start.message, 'A verification code was sent.');
      expect(start.expiresIn, 600);
      expect(registrationToken, 'b' * 64);
      expect(accessToken, 'registered-token');
      expect(requests.map((request) => request.uri.path), [
        '/api/v1/auth/register/start',
        '/api/v1/auth/register/verify',
        '/api/v1/auth/register/complete',
      ]);
      expect(requests.last.data, {
        'registration_token': 'b' * 64,
        'password': 'StrongPass1',
        'password_confirmation': 'StrongPass1',
      });
    },
  );

  test('registration does not accept a missing or malformed token', () async {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: options,
              data: {
                'success': true,
                'data': {'registration_token': 'not-a-valid-token'},
              },
            ),
          );
        },
      ),
    );

    await expectLater(
      authApi.verifyRegistration(customerNumber: 'FB-123', otp: '123456'),
      throwsA(isA<ApiException>()),
    );
  });

  test(
    'password reset uses the supported endpoints and response contracts',
    () async {
      final requests = <RequestOptions>[];
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options);
            final envelope = switch (options.uri.path) {
              '/api/v1/auth/forgot-password' => {
                'success': true,
                'data': {'expires_in': 600},
                'message': 'If the account is eligible, a reset code will be sent to the phone number on file.',
              },
              '/api/v1/auth/verify-reset-otp' => {
                'success': true,
                'data': {'reset_token': 'd' * 64, 'expires_in': 600},
                'message': 'Verification successful.',
              },
              '/api/v1/auth/reset-password' => {
                'success': true,
                'data': [],
                'message': 'Password reset completed. Please sign in with your new password.',
              },
              '/api/v1/auth/logout' => {
                'success': true,
                'data': [],
                'message': 'Logout successful.',
              },
              _ => throw StateError('Unexpected endpoint: ${options.uri.path}'),
            };
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: options,
                data: envelope,
              ),
            );
          },
        ),
      );

      final start = await authApi.requestPasswordReset('FB-123');
      final resetGrant = await authApi.verifyPasswordResetOtp(
        customerNumber: 'FB-123',
        otp: '123456',
      );
      final resetToken = resetGrant.token;
      final completion = await authApi.resetPassword(
        resetToken: resetToken,
        password: 'ResetPass123',
        passwordConfirmation: 'ResetPass123',
      );
      await authApi.logout();

      expect(
        start.message,
        'If the account is eligible, a reset code will be sent to the phone number on file.',
      );
      expect(start.expiresIn, 600);
      expect(resetToken, 'd' * 64);
      expect(resetGrant.expiresIn, 600);
      expect(
        completion.message,
        'Password reset completed. Please sign in with your new password.',
      );
      expect(requests.map((request) => request.uri.path), [
        '/api/v1/auth/forgot-password',
        '/api/v1/auth/verify-reset-otp',
        '/api/v1/auth/reset-password',
        '/api/v1/auth/logout',
      ]);
      expect(requests[0].data, {'customer_number': 'FB-123'});
      expect(requests[1].data, {'customer_number': 'FB-123', 'otp': '123456'});
      expect(requests[2].data, {
        'reset_token': 'd' * 64,
        'password': 'ResetPass123',
        'password_confirmation': 'ResetPass123',
      });
      expect(requests[3].data, isEmpty);
    },
  );

  test('password reset reports backend rate limits safely', () async {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.badResponse,
              response: Response<Map<String, dynamic>>(
                requestOptions: options,
                statusCode: 429,
                data: {
                  'success': false,
                  'message': 'Too many requests. Please try again later.',
                },
              ),
            ),
          );
        },
      ),
    );

    await expectLater(
      authApi.requestPasswordReset('FB-123'),
      throwsA(
        isA<ApiException>()
            .having((exception) => exception.statusCode, 'statusCode', 429)
            .having(
              (exception) => exception.message,
              'message',
              'Too many requests. Please try again later.',
            ),
      ),
    );
  });

  test(
    'reset flow keeps tokens in memory and clears them explicitly',
    () async {
      var now = DateTime.utc(2026, 11, 28);
      final flow = PasswordResetFlow(now: () => now);

      expect(flow.hasResetToken, isFalse);
      flow.storeResetToken('e' * 64, expiresIn: 600);
      expect(flow.hasResetToken, isTrue);
      expect(flow.resetToken, 'e' * 64);
      flow.clear();
      expect(flow.hasResetToken, isFalse);
      expect(flow.resetToken, isNull);

      flow.storeResetToken('e' * 64, expiresIn: 600);
      now = now.add(const Duration(minutes: 11));
      expect(flow.hasResetToken, isFalse);
      expect(flow.resetToken, isNull);

      expect(
        () => flow.storeResetToken('malformed', expiresIn: 600),
        throwsArgumentError,
      );
    },
  );
}
