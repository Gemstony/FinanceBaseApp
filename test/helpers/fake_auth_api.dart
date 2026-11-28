import 'package:financebaseapp/features/auth/data/auth_api_service.dart';

class FakeAuthApi implements AuthApi {
  Object? loginError;
  Object? registrationError;
  Object? verificationError;
  Object? completionError;
  Object? passwordResetStartError;
  Object? passwordResetOtpError;
  Object? passwordResetError;
  Object? logoutError;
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

  @override
  Future<AuthActionResult> requestPasswordReset(String customerNumber) async {
    requests.add('forgot:$customerNumber');
    if (passwordResetStartError != null) throw passwordResetStartError!;
    return const AuthActionResult(
      message: 'If the account is eligible, a reset code will be sent to the phone number on file.',
      expiresIn: 600,
    );
  }

  @override
  Future<PasswordResetGrant> verifyPasswordResetOtp({
    required String customerNumber,
    required String otp,
  }) async {
    requests.add('verify-reset:$customerNumber:$otp');
    if (passwordResetOtpError != null) throw passwordResetOtpError!;
    return PasswordResetGrant(token: 'd' * 64, expiresIn: 600);
  }

  @override
  Future<AuthActionResult> resetPassword({
    required String resetToken,
    required String password,
    required String passwordConfirmation,
  }) async {
    requests.add('reset:$resetToken:$password:$passwordConfirmation');
    if (passwordResetError != null) throw passwordResetError!;
    return const AuthActionResult(
      message:
          'Password reset completed. Please sign in with your new password.',
    );
  }

  @override
  Future<void> logout() async {
    requests.add('logout');
    if (logoutError != null) throw logoutError!;
  }
}
