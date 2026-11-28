import 'package:financebaseapp/features/auth/data/auth_api_service.dart';

class FakeAuthApi implements AuthApi {
  Object? loginError;
  Object? registrationError;
  Object? verificationError;
  Object? completionError;
  final requests = <String>[];

  @override
  Future<String> login({
    required String customerNumber,
    required String password,
  }) async {
    requests.add('login:$customerNumber:$password');
    if (loginError != null) throw loginError!;
    return 'issued-access-token';
  }

  @override
  Future<AuthActionResult> startRegistration(String customerNumber) async {
    requests.add('register:$customerNumber');
    if (registrationError != null) throw registrationError!;
    return const AuthActionResult(
      message: 'A verification code was sent.',
      expiresIn: 600,
    );
  }

  @override
  Future<String> verifyRegistration({
    required String customerNumber,
    required String otp,
  }) async {
    requests.add('verify:$customerNumber:$otp');
    if (verificationError != null) throw verificationError!;
    return 'a' * 64;
  }

  @override
  Future<String> completeRegistration({
    required String registrationToken,
    required String password,
    required String passwordConfirmation,
  }) async {
    requests.add('complete:$registrationToken:$password:$passwordConfirmation');
    if (completionError != null) throw completionError!;
    return 'issued-registration-token';
  }
}
