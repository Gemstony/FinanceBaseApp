import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/core/auth/auth_session.dart';
import 'package:financebaseapp/core/errors/api_exception.dart';
import 'package:financebaseapp/core/storage/token_storage.dart';
import 'package:financebaseapp/core/widgets/main_navigation_shell.dart';
import 'package:financebaseapp/features/auth/data/password_reset_flow.dart';
import 'package:financebaseapp/routing/app_routes.dart';

import '../helpers/fake_auth_api.dart';
import '../helpers/fake_customer_account_api.dart';
import '../helpers/fake_customer_notifications_api.dart';
import '../helpers/fake_customer_payment_api.dart';
import '../helpers/fake_loan_api.dart';

void main() {
  test('saving and signing out updates the in-memory auth state', () async {
    final storage = _MemoryTokenStorage();
    final session = AuthSession(tokenStorage: storage);
    await session.restoration;

    await session.saveAccessToken('issued-token');
    expect(session.isAuthenticated, isTrue);
    expect(storage.token, 'issued-token');

    await session.signOut();
    expect(session.isAuthenticated, isFalse);
    expect(storage.token, isNull);
    session.dispose();
  });

  testWidgets('shows a loading route until session restoration completes', (
    tester,
  ) async {
    final tokenCompleter = Completer<String?>();
    final storage = _MemoryTokenStorage(readResult: tokenCompleter.future);
    final session = AuthSession(tokenStorage: storage);
    final router = AppRouter.create(
      authSession: session,
      authApi: FakeAuthApi(),
      accountApi: FakeCustomerAccountApi(),
      mediaPicker: FakeAccountMediaPicker(),
      passwordResetFlow: PasswordResetFlow(),
    );
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pump();

    expect(find.text('Restoring your session...'), findsOneWidget);

    tokenCompleter.complete(null);
    await tester.pumpAndSettle();

    expect(find.text('Your Institution'), findsOneWidget);
  });

  testWidgets('redirects authenticated customers away from sign in', (
    tester,
  ) async {
    final storage = _MemoryTokenStorage(token: 'valid-token');
    final session = AuthSession(tokenStorage: storage);
    await session.restoration;
    final router = AppRouter.create(
      authSession: session,
      authApi: FakeAuthApi(),
      accountApi: FakeCustomerAccountApi(),
      mediaPicker: FakeAccountMediaPicker(),
      passwordResetFlow: PasswordResetFlow(),
    );
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    router.go(AppRoutes.login);
    await tester.pumpAndSettle();

    expect(find.text('Dashboard unavailable'), findsOneWidget);
  });

  testWidgets('protects profile and document routes from signed-out access', (
    tester,
  ) async {
    final session = AuthSession(tokenStorage: _MemoryTokenStorage());
    await session.restoration;
    final router = AppRouter.create(
      authSession: session,
      authApi: FakeAuthApi(),
      accountApi: FakeCustomerAccountApi(),
      mediaPicker: FakeAccountMediaPicker(),
      passwordResetFlow: PasswordResetFlow(),
    );
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    router.go(AppRoutes.profile);
    await tester.pumpAndSettle();
    expect(find.text('Your Institution'), findsOneWidget);

    router.go(AppRoutes.documents);
    await tester.pumpAndSettle();
    expect(find.text('Your Institution'), findsOneWidget);

    router.go(AppRoutes.privacyPolicy);
    await tester.pumpAndSettle();
    expect(find.text('Your Institution'), findsOneWidget);
  });

  testWidgets('main navigation has five grouped sections', (tester) async {
    final session = AuthSession(
      tokenStorage: _MemoryTokenStorage(token: 'valid-token'),
    );
    await session.restoration;
    final router = AppRouter.create(
      authSession: session,
      authApi: FakeAuthApi(),
      accountApi: FakeCustomerAccountApi(),
      mediaPicker: FakeAccountMediaPicker(),
      passwordResetFlow: PasswordResetFlow(),
    );
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationDestination), findsNWidgets(5));
    await tester.tap(find.text('Accounts').last);
    await tester.pumpAndSettle();
    expect(find.text('Your accounts'), findsOneWidget);
    expect(find.text('Profile'), findsWidgets);
  });

  testWidgets(
    'notification polling refreshes when active and stops on sign-out',
    (tester) async {
      final session = AuthSession(
        tokenStorage: _MemoryTokenStorage(token: 'valid-token'),
      );
      await session.restoration;
      final notificationsApi = FakeCustomerNotificationsApi()..unreadCount = 3;
      addTearDown(session.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: MainNavigationShell(
            currentLocation: AppRoutes.home,
            authSession: session,
            notificationsApi: notificationsApi,
            child: const Text('Home'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(notificationsApi.requests, ['list:1']);
      expect(find.text('3'), findsOneWidget);

      await tester.pump(const Duration(seconds: 29));
      expect(notificationsApi.requests, ['list:1']);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(notificationsApi.requests, ['list:1', 'list:1']);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      await tester.pump(const Duration(seconds: 60));
      expect(notificationsApi.requests, ['list:1', 'list:1']);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(notificationsApi.requests, ['list:1', 'list:1', 'list:1']);

      await session.signOut();
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 60));
      expect(notificationsApi.requests, ['list:1', 'list:1', 'list:1']);
    },
  );

  testWidgets('notifications are reachable in the authenticated app shell', (
    tester,
  ) async {
    final session = AuthSession(
      tokenStorage: _MemoryTokenStorage(token: 'valid-token'),
    );
    await session.restoration;
    final router = AppRouter.create(
      authSession: session,
      authApi: FakeAuthApi(),
      accountApi: FakeCustomerAccountApi(),
      notificationsApi: FakeCustomerNotificationsApi(),
      mediaPicker: FakeAccountMediaPicker(),
      passwordResetFlow: PasswordResetFlow(),
    );
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    router.go(AppRoutes.notifications);
    await tester.pumpAndSettle();

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('You are all caught up'), findsOneWidget);
  });

  testWidgets('payment instructions are reachable for an authenticated loan', (
    tester,
  ) async {
    final session = AuthSession(
      tokenStorage: _MemoryTokenStorage(token: 'valid-token'),
    );
    await session.restoration;
    final paymentApi = FakeCustomerPaymentApi();
    final router = AppRouter.create(
      authSession: session,
      authApi: FakeAuthApi(),
      accountApi: FakeCustomerAccountApi(),
      loanApi: FakeLoanApi(),
      paymentApi: paymentApi,
      mediaPicker: FakeAccountMediaPicker(),
      passwordResetFlow: PasswordResetFlow(),
    );
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    router.go(AppRoutes.paymentInformationPath(8));
    await tester.pumpAndSettle();

    expect(find.text('Pay your loan'), findsOneWidget);
    expect(find.byKey(const Key('payment-control-number')), findsOneWidget);
    expect(paymentApi.requests, contains('instructions:8'));
  });

  testWidgets('signing out removes the token and returns to the public route', (
    tester,
  ) async {
    final storage = _MemoryTokenStorage(token: 'valid-token');
    final session = AuthSession(tokenStorage: storage);
    await session.restoration;
    final router = AppRouter.create(
      authSession: session,
      authApi: FakeAuthApi(),
      accountApi: FakeCustomerAccountApi(),
      mediaPicker: FakeAccountMediaPicker(),
      passwordResetFlow: PasswordResetFlow(),
    );
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();

    expect(storage.token, isNull);
    expect(find.text('Your Institution'), findsOneWidget);
  });

  testWidgets('logout clears the local session when the API is unavailable', (
    tester,
  ) async {
    final storage = _MemoryTokenStorage(token: 'valid-token');
    final session = AuthSession(tokenStorage: storage);
    await session.restoration;
    final authApi = FakeAuthApi()
      ..logoutError = const ApiException(
        type: ApiErrorType.network,
        message: 'Unable to connect. Check your internet connection.',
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
    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();

    expect(authApi.requests, ['logout']);
    expect(storage.token, isNull);
    expect(session.isAuthenticated, isFalse);
    expect(find.text('Your Institution'), findsOneWidget);
    expect(
      find.text(
        'Signed out on this device. Reconnect to revoke your server session.',
      ),
      findsOneWidget,
    );
  });
}

class _MemoryTokenStorage implements TokenStorage {
  _MemoryTokenStorage({this.token, this.readResult});

  String? token;
  final Future<String?>? readResult;

  @override
  Future<void> deleteToken() async {
    token = null;
  }

  @override
  Future<String?> readToken() => readResult ?? Future.value(token);

  @override
  Future<void> writeToken(String token) async {
    this.token = token;
  }
}
