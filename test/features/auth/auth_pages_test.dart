import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/core/auth/auth_session.dart';
import 'package:financebaseapp/core/errors/api_exception.dart';
import 'package:financebaseapp/core/storage/token_storage.dart';
import 'package:financebaseapp/routing/app_routes.dart';

import '../../helpers/fake_auth_api.dart';

void main() {
  testWidgets('login validates inputs and stores a successful access token', (
    tester,
  ) async {
    final storage = _MemoryTokenStorage();
    final session = AuthSession(tokenStorage: storage);
    await session.restoration;
    final authApi = FakeAuthApi();
    final router = AppRouter.create(authSession: session, authApi: authApi);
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
    final router = AppRouter.create(authSession: session, authApi: authApi);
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
    final router = AppRouter.create(authSession: session, authApi: authApi);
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
    final router = AppRouter.create(authSession: session, authApi: authApi);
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
