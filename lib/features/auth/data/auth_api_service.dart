import '../../../core/errors/api_exception.dart';
import '../../../core/network/api_client.dart';

abstract interface class AuthApi {
  Future<String> login({
    required String customerNumber,
    required String password,
  });

  Future<AuthActionResult> startRegistration(String customerNumber);

  Future<String> verifyRegistration({
    required String customerNumber,
    required String otp,
  });

  Future<String> completeRegistration({
    required String registrationToken,
    required String password,
    required String passwordConfirmation,
  });

  Future<AuthActionResult> requestPasswordReset(String customerNumber);

  Future<PasswordResetGrant> verifyPasswordResetOtp({
    required String customerNumber,
    required String otp,
  });

  Future<AuthActionResult> resetPassword({
    required String resetToken,
    required String password,
    required String passwordConfirmation,
  });

  Future<void> logout();
}

class PasswordResetGrant {
  const PasswordResetGrant({required this.token, required this.expiresIn});

  final String token;
  final int expiresIn;
}

class AuthActionResult {
  const AuthActionResult({required this.message, this.expiresIn});

  final String message;
  final int? expiresIn;
}

class AuthApiService implements AuthApi {
  const AuthApiService({required this.apiClient});

  final ApiClient apiClient;

  @override
  Future<String> login({
    required String customerNumber,
    required String password,
  }) async {
    try {
      final data = await _post('auth/login', {
        'customer_number': customerNumber,
        'password': password,
      });
      return _requiredString(data, 'access_token');
    } on ApiException catch (exception) {
      if (exception.statusCode == 401) {
        throw const ApiException(
          type: ApiErrorType.unauthorized,
          statusCode: 401,
          message: 'Customer number or password is incorrect.',
        );
      }
      rethrow;
    }
  }

  @override
  Future<AuthActionResult> startRegistration(String customerNumber) async {
    final response = await _postResponse('auth/register/start', {
      'customer_number': customerNumber,
    });
    return AuthActionResult(
      message: _message(response),
      expiresIn: _expiresIn(response),
    );
  }

  @override
  Future<String> verifyRegistration({
    required String customerNumber,
    required String otp,
  }) async {
    final data = await _post('auth/register/verify', {
      'customer_number': customerNumber,
      'otp': otp,
    });
    final token = _requiredString(data, 'registration_token');
    if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(token)) {
      throw const ApiException(
        type: ApiErrorType.unexpected,
        message: 'The verification response was invalid. Please try again.',
      );
    }
    return token;
  }

  @override
  Future<String> completeRegistration({
    required String registrationToken,
    required String password,
    required String passwordConfirmation,
  }) async {
    final data = await _post('auth/register/complete', {
      'registration_token': registrationToken,
      'password': password,
      'password_confirmation': passwordConfirmation,
    });
    return _requiredString(data, 'access_token');
  }

  @override
  Future<AuthActionResult> requestPasswordReset(String customerNumber) async {
    final response = await _postResponse('auth/forgot-password', {
      'customer_number': customerNumber,
    });
    return AuthActionResult(
      message: _message(response),
      expiresIn: _expiresIn(response),
    );
  }

  @override
  Future<PasswordResetGrant> verifyPasswordResetOtp({
    required String customerNumber,
    required String otp,
  }) async {
    final response = await _postResponse('auth/verify-reset-otp', {
      'customer_number': customerNumber,
      'otp': otp,
    });
    final data = _map(response['data']);
    if (data == null) {
      throw const ApiException(
        type: ApiErrorType.unexpected,
        message: 'The service returned an invalid response. Please try again.',
      );
    }
    final token = _requiredString(data, 'reset_token');
    final expiresIn = _expiresIn(response);
    if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(token) ||
        expiresIn == null ||
        expiresIn <= 0) {
      throw const ApiException(
        type: ApiErrorType.unexpected,
        message: 'The verification response was invalid. Please try again.',
      );
    }
    return PasswordResetGrant(token: token, expiresIn: expiresIn);
  }

  @override
  Future<AuthActionResult> resetPassword({
    required String resetToken,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await _postResponse('auth/reset-password', {
      'reset_token': resetToken,
      'password': password,
      'password_confirmation': passwordConfirmation,
    });
    return AuthActionResult(message: _message(response));
  }

  @override
  Future<void> logout() async {
    await _postResponse('auth/logout', const {});
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, Object?> body,
  ) async {
    final response = await _postResponse(path, body);
    final data = _map(response['data']);
    if (response['success'] != true || data == null) {
      throw ApiException(
        type: ApiErrorType.unexpected,
        message: _message(response),
      );
    }
    return data;
  }

  Future<Map<String, dynamic>> _postResponse(
    String path,
    Map<String, Object?> body,
  ) async {
    final response = await apiClient.post<dynamic>(path, data: body);
    final envelope = _map(response.data);
    if (envelope == null || envelope['success'] != true) {
      throw const ApiException(
        type: ApiErrorType.unexpected,
        message: 'The service returned an invalid response. Please try again.',
      );
    }
    return envelope;
  }

  static Map<String, dynamic>? _map(Object? value) {
    if (value is! Map) return null;
    return value.map((key, value) => MapEntry(key.toString(), value));
  }

  static String _requiredString(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is String && value.trim().isNotEmpty) return value;
    throw const ApiException(
      type: ApiErrorType.unexpected,
      message: 'The service returned an invalid response. Please try again.',
    );
  }

  static String _message(Map<String, dynamic> response) {
    final message = response['message'];
    return message is String && message.trim().isNotEmpty
        ? message.trim()
        : 'Your request could not be completed. Please try again.';
  }

  static int? _expiresIn(Map<String, dynamic> response) {
    final data = _map(response['data']);
    final value = data?['expires_in'];
    return value is num ? value.toInt() : null;
  }
}
