import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/core/auth/auth_session.dart';
import 'package:financebaseapp/core/errors/api_exception.dart';
import 'package:financebaseapp/core/storage/token_storage.dart';
import 'package:financebaseapp/features/auth/data/password_reset_flow.dart';
import 'package:financebaseapp/routing/app_routes.dart';

import '../../helpers/fake_customer_account_api.dart';
import '../../helpers/fake_auth_api.dart';

void main() {
  testWidgets('login validates inputs and stores a successful access token', (
    tester,
  ) async {
    final storage = _MemoryTokenStorage();
    final session = AuthSession(tokenStorage: storage);
    await session.restoration;
    final authApi = FakeAuthApi();
    final router = AppRouter.create(
      authSession: session,
      authApi: authApi,
      accountApi: FakeCustomerAccountApi(),
      mediaPicker: FakeAccountMediaPicker(),
      passwordResetFlow: PasswordResetFlow(),
    );
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'assets/images/site_logo.png',
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Sign in').last);
    await tester.tap(find.text('Sign in').last);
    await tester.pumpAndSettle();
    expect(find.text('Enter your customer number.'), findsOneWidget);

    await tester.ensureVisible(find.byType(TextFormField).at(0));
    await tester.enterText(find.byType(TextFormField).at(0), 'FB-123');
    await tester.ensureVisible(find.byType(TextFormField).at(1));
    await tester.enterText(find.byType(TextFormField).at(1), 'StrongPass1');
    await tester.ensureVisible(find.text('Sign in').last);
    await tester.tap(find.text('Sign in').last);
    await tester.pumpAndSettle();

    expect(storage.token, 'issued-access-token');
    expect(
      find.text('You have pushed the button this many times:'),
      findsOneWidget,
    );
    expect(authApi.requests, ['login:FB-123:StrongPass1']);
  });

  testWidgets('registration completes start, OTP, and set-password steps', (
    tester,
  ) async {
    final storage = _MemoryTokenStorage();
    final session = AuthSession(tokenStorage: storage);
    await session.restoration;
    final authApi = FakeAuthApi();
    final router = AppRouter.create(
      authSession: session,
      authApi: authApi,
      accountApi: FakeCustomerAccountApi(),
      mediaPicker: FakeAccountMediaPicker(),
      passwordResetFlow: PasswordResetFlow(),
    );
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.text('New to mobile banking? Register your account'),
    );
    await tester.tap(find.text('New to mobile banking? Register your account'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(TextFormField).at(0));
    await tester.enterText(find.byType(TextFormField).at(0), 'FB-456');
    await tester.ensureVisible(find.text('Send verification code'));
    await tester.tap(find.text('Send verification code'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your\nverification code.'), findsOneWidget);

    await tester.ensureVisible(find.byType(TextFormField).at(0));
    await tester.enterText(find.byType(TextFormField).at(0), '123456');
    await tester.ensureVisible(find.text('Verify code'));
    await tester.tap(find.text('Verify code'));
    await tester.pumpAndSettle();
    expect(find.text('Create your\npassword.'), findsOneWidget);

    await tester.ensureVisible(find.byType(TextFormField).at(0));
    await tester.enterText(find.byType(TextFormField).at(0), 'StrongPass1');
    await tester.ensureVisible(find.byType(TextFormField).at(1));
    await tester.enterText(find.byType(TextFormField).at(1), 'StrongPass1');
    await tester.ensureVisible(find.text('Create password'));
    await tester.tap(find.text('Create password'));
    await tester.pumpAndSettle();

    expect(storage.token, 'issued-registration-token');
    expect(
      find.text('You have pushed the button this many times:'),
      findsOneWidget,
    );
    expect(authApi.requests, [
      'register:FB-456',
      'verify:FB-456:123456',
      'complete:${'a' * 64}:StrongPass1:StrongPass1',
    ]);
  });

  testWidgets('set-password client validation matches backend policy', (
    tester,
  ) async {
    final session = AuthSession(tokenStorage: _MemoryTokenStorage());
    await session.restoration;
    final authApi = FakeAuthApi();
    final router = AppRouter.create(
      authSession: session,
      authApi: authApi,
      accountApi: FakeCustomerAccountApi(),
      mediaPicker: FakeAccountMediaPicker(),
      passwordResetFlow: PasswordResetFlow(),
    );
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    router.go(AppRoutes.setPassword, extra: 'c' * 64);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(TextFormField).at(0));
    await tester.enterText(find.byType(TextFormField).at(0), 'weak');
    await tester.ensureVisible(find.byType(TextFormField).at(1));
    await tester.enterText(find.byType(TextFormField).at(1), 'weak');
    await tester.ensureVisible(find.text('Create password'));
    await tester.tap(find.text('Create password'));
    await tester.pumpAndSettle();

    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    expect(authApi.requests, isEmpty);
  });

  testWidgets('invalid registration code stays on verification step', (
    tester,
  ) async {
    final session = AuthSession(tokenStorage: _MemoryTokenStorage());
    await session.restoration;
    final authApi = FakeAuthApi()
      ..verificationError = const ApiException(
        type: ApiErrorType.validation,
        statusCode: 422,
        message: 'The verification code is invalid or expired.',
      );
    final router = AppRouter.create(
      authSession: session,
      authApi: authApi,
      accountApi: FakeCustomerAccountApi(),
      mediaPicker: FakeAccountMediaPicker(),
      passwordResetFlow: PasswordResetFlow(),
    );
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    router.go(AppRoutes.registrationOtp, extra: 'FB-789');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(TextFormField).at(0));
    await tester.enterText(find.byType(TextFormField).at(0), '000000');
    await tester.ensureVisible(find.text('Verify code'));
    await tester.tap(find.text('Verify code'));
    await tester.pumpAndSettle();

    expect(
      find.text('The verification code is invalid or expired.'),
      findsOneWidget,
    );
    expect(find.text('Create your\npassword.'), findsNothing);
  });

  testWidgets('password reset completes and returns to sign in', (
    tester,
  ) async {
    final storage = _MemoryTokenStorage();
    final session = AuthSession(tokenStorage: storage);
    await session.restoration;
    final flow = PasswordResetFlow();
    final authApi = FakeAuthApi();
    final router = AppRouter.create(
      authSession: session,
      authApi: authApi,
      accountApi: FakeCustomerAccountApi(),
      mediaPicker: FakeAccountMediaPicker(),
      passwordResetFlow: flow,
    );
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Forgot password?'));
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(TextFormField).at(0));
    await tester.enterText(find.byType(TextFormField).at(0), 'FB-900');
    await tester.ensureVisible(find.text('Send reset code'));
    await tester.tap(find.text('Send reset code'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'If the account is eligible, a reset code will be sent to the phone number on file.',
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byType(TextFormField).at(0));
    await tester.enterText(find.byType(TextFormField).at(0), '654321');
    await tester.ensureVisible(find.text('Verify reset code'));
    await tester.tap(find.text('Verify reset code'));
    await tester.pumpAndSettle();
    expect(flow.resetToken, 'd' * 64);

    await tester.ensureVisible(find.byType(TextFormField).at(0));
    await tester.enterText(find.byType(TextFormField).at(0), 'ResetPass123');
    await tester.ensureVisible(find.byType(TextFormField).at(1));
    await tester.enterText(find.byType(TextFormField).at(1), 'ResetPass123');
    await tester.ensureVisible(find.text('Reset password'));
    await tester.tap(find.text('Reset password'));
    await tester.pumpAndSettle();

    expect(flow.hasResetToken, isFalse);
    expect(storage.token, isNull);
    expect(
      find.text(
        'Password reset completed. Please sign in with your new password.',
      ),
      findsOneWidget,
    );
    expect(authApi.requests, [
      'forgot:FB-900',
      'verify-reset:FB-900:654321',
      'reset:${'d' * 64}:ResetPass123:ResetPass123',
    ]);
  });

  testWidgets('password reset displays rate-limit errors', (tester) async {
    final session = AuthSession(tokenStorage: _MemoryTokenStorage());
    await session.restoration;
    final authApi = FakeAuthApi()
      ..passwordResetStartError = const ApiException(
        type: ApiErrorType.unexpected,
        statusCode: 429,
        message: 'Too many requests. Please try again later.',
      );
    final router = AppRouter.create(
      authSession: session,
      authApi: authApi,
      accountApi: FakeCustomerAccountApi(),
      mediaPicker: FakeAccountMediaPicker(),
      passwordResetFlow: PasswordResetFlow(),
    );
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    router.go(AppRoutes.forgotPassword);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(TextFormField).at(0));
    await tester.enterText(find.byType(TextFormField).at(0), 'FB-404');
    await tester.ensureVisible(find.text('Send reset code'));
    await tester.tap(find.text('Send reset code'));
    await tester.pumpAndSettle();

    expect(
      find.text('Too many requests. Please try again later.'),
      findsOneWidget,
    );
    expect(find.text('Enter the six-digit code.'), findsNothing);
  });

  testWidgets('expired reset OTP keeps customer on verification', (
    tester,
  ) async {
    final session = AuthSession(tokenStorage: _MemoryTokenStorage());
    await session.restoration;
    final flow = PasswordResetFlow();
    final authApi = FakeAuthApi()
      ..passwordResetOtpError = const ApiException(
        type: ApiErrorType.validation,
        statusCode: 422,
        message: 'The verification code is invalid or expired.',
      );
    final router = AppRouter.create(
      authSession: session,
      authApi: authApi,
      accountApi: FakeCustomerAccountApi(),
      mediaPicker: FakeAccountMediaPicker(),
      passwordResetFlow: flow,
    );
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    router.go(AppRoutes.forgotPassword);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(TextFormField).at(0));
    await tester.enterText(find.byType(TextFormField).at(0), 'FB-901');
    await tester.ensureVisible(find.text('Send reset code'));
    await tester.tap(find.text('Send reset code'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(TextFormField).at(0));
    await tester.enterText(find.byType(TextFormField).at(0), '000000');
    await tester.ensureVisible(find.text('Verify reset code'));
    await tester.tap(find.text('Verify reset code'));
    await tester.pumpAndSettle();

    expect(
      find.text('The verification code is invalid or expired.'),
      findsOneWidget,
    );
    expect(flow.hasResetToken, isFalse);
    expect(find.text('Choose a new\npassword.'), findsNothing);
  });
}

class _MemoryTokenStorage implements TokenStorage {
  String? token;

  @override
  Future<void> deleteToken() async {
    token = null;
  }

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> writeToken(String token) async {
    this.token = token;
  }
}
