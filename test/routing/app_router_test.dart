import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/core/auth/auth_session.dart';
import 'package:financebaseapp/core/storage/token_storage.dart';
import 'package:financebaseapp/routing/app_routes.dart';

import '../helpers/fake_auth_api.dart';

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
    );
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pump();

    expect(find.text('Restoring your session...'), findsOneWidget);

    tokenCompleter.complete(null);
    await tester.pumpAndSettle();

    expect(find.text('Your finances,\nwithin reach.'), findsOneWidget);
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
    );
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    router.go(AppRoutes.login);
    await tester.pumpAndSettle();

    expect(
      find.text('You have pushed the button this many times:'),
      findsOneWidget,
    );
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
    );
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();

    expect(storage.token, isNull);
    expect(find.text('Your finances,\nwithin reach.'), findsOneWidget);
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
