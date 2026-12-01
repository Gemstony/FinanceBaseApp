import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:financebaseapp/core/auth/auth_session.dart';
import 'package:financebaseapp/core/storage/token_storage.dart';
import 'package:financebaseapp/features/auth/data/password_reset_flow.dart';
import 'package:financebaseapp/features/profile/data/account_media_picker.dart';
import 'package:financebaseapp/features/profile/data/customer_account_api.dart';
import 'package:financebaseapp/features/profile/data/login_history_item.dart';
import 'package:financebaseapp/features/profile/data/paginated_result.dart';
import 'package:financebaseapp/features/notifications/data/customer_notifications_api.dart';
import 'package:financebaseapp/routing/app_routes.dart';

import '../../helpers/fake_auth_api.dart';
import '../../helpers/fake_customer_account_api.dart';
import '../../helpers/fake_customer_notifications_api.dart';

void main() {
  testWidgets(
    'profile displays permitted fields and refreshes an email update',
    (tester) async {
      final session = AuthSession(
        tokenStorage: _MemoryTokenStorage('customer-token'),
      );
      await session.restoration;
      final accountApi = FakeCustomerAccountApi();
      accountApi.profile = accountApi.profile.copyWith(
        address: 'Old address',
        occupation: 'Teacher',
        monthlyIncome: 1200.5,
        dateOfBirth: '1990-01-01',
        gender: 'female',
      );
      final router = _router(session, accountApi, FakeAccountMediaPicker());
      addTearDown(router.dispose);
      addTearDown(session.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      router.go(AppRoutes.profile);
      await tester.pumpAndSettle();

      expect(find.text('Ada Customer'), findsNWidgets(2));
      expect(find.text('0712345678'), findsOneWidget);
      expect(find.text('Old address'), findsOneWidget);
      expect(find.text('Teacher'), findsOneWidget);
      expect(find.text('1200.50'), findsOneWidget);
      expect(find.text('1990-01-01'), findsOneWidget);
      expect(find.text('Female'), findsOneWidget);
      expect(find.text('Central · CEN'), findsOneWidget);

      await tester.tap(find.byTooltip('Edit profile'));
      await tester.pumpAndSettle();
      expect(find.text('Phone number'), findsOneWidget);
      await tester.enterText(
        find.byWidgetPredicate(
          (widget) =>
              widget is TextFormField &&
              widget.controller?.text == 'ada@example.com',
        ),
        'updated@example.com',
      );
      await tester.enterText(
        find.byWidgetPredicate(
          (widget) =>
              widget is TextFormField &&
              widget.controller?.text == 'Old address',
        ),
        'New address',
      );
      await tester.enterText(
        find.byWidgetPredicate(
          (widget) =>
              widget is TextFormField && widget.controller?.text == '1200.50',
        ),
        '1450.75',
      );
      await tester.ensureVisible(find.text('Save changes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();

      expect(find.text('updated@example.com'), findsOneWidget);
      expect(accountApi.profile.address, 'New address');
      expect(accountApi.profile.monthlyIncome, 1450.75);
      expect(accountApi.requests.first, 'profile:get');
      expect(
        accountApi.requests[1],
        startsWith('profile:update:{email: updated@example.com'),
      );
    },
  );

  testWidgets('phone changes are applied only after SMS verification', (
    tester,
  ) async {
    final session = AuthSession(
      tokenStorage: _MemoryTokenStorage('customer-token'),
    );
    await session.restoration;
    final accountApi = FakeCustomerAccountApi();
    final router = _router(session, accountApi, FakeAccountMediaPicker());
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    router.go(AppRoutes.profile);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit profile'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '0712345679');
    await tester.tap(find.text('Verify phone change'));
    await tester.pumpAndSettle();

    expect(find.textContaining('code sent to 07******79'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.text('Confirm phone'));
    await tester.pumpAndSettle();

    expect(find.text('Phone number verified and updated.'), findsOneWidget);
    expect(accountApi.profile.phone, '0712345679');
    expect(accountApi.requests, [
      'profile:get',
      'phone:start:0712345679',
      'phone:verify:0712345679:123456',
    ]);
  });

  testWidgets(
    'profile photo rejects invalid files and refreshes after upload',
    (tester) async {
      final session = AuthSession(
        tokenStorage: _MemoryTokenStorage('customer-token'),
      );
      await session.restoration;
      final accountApi = FakeCustomerAccountApi();
      final mediaPicker = FakeAccountMediaPicker()
        ..photo = PickedMedia(
          name: 'profile.svg',
          bytes: Uint8List.fromList([1, 2, 3]),
        );
      final router = _router(session, accountApi, mediaPicker);
      addTearDown(router.dispose);
      addTearDown(session.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      router.go(AppRoutes.profile);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose photo'));
      await tester.pumpAndSettle();

      expect(find.text('Choose a JPG, PNG, or WebP image.'), findsOneWidget);
      expect(accountApi.requests, ['profile:get']);

      mediaPicker.photo = PickedMedia(
        name: 'profile.png',
        bytes: base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
        ),
      );
      await tester.tap(find.text('Choose photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save photo'));
      await tester.pumpAndSettle();

      expect(accountApi.profile.photoUrl, 'https://example.test/profile.jpg');
      expect(accountApi.requests, [
        'profile:get',
        'profile:photo:profile.png:${mediaPicker.photo!.bytes.length}',
        'profile:get',
      ]);
    },
  );

  testWidgets('documents reject unsupported files and upload accepted ones', (
    tester,
  ) async {
    final session = AuthSession(
      tokenStorage: _MemoryTokenStorage('customer-token'),
    );
    await session.restoration;
    final accountApi = FakeCustomerAccountApi();
    final mediaPicker = FakeAccountMediaPicker()
      ..document = PickedMedia(
        name: 'script.exe',
        bytes: Uint8List.fromList([1, 2, 3]),
      );
    final router = _router(session, accountApi, mediaPicker);
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    router.go(AppRoutes.documents);
    await tester.pumpAndSettle();
    expect(find.text('No documents yet'), findsOneWidget);
    await tester.tap(find.text('Upload document'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('NIDA ID').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose file'));
    await tester.pumpAndSettle();
    expect(
      find.text('Choose a PDF, JPG, PNG, DOC, or DOCX file.'),
      findsOneWidget,
    );
    expect(
      accountApi.requests.where(
        (request) => request.startsWith('documents:upload'),
      ),
      isEmpty,
    );

    mediaPicker.document = PickedMedia(
      name: 'identity.pdf',
      bytes: Uint8List.fromList([37, 80, 68, 70]),
    );
    await tester.tap(find.text('Choose file'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Upload document'));
    await tester.pumpAndSettle();

    expect(find.text('NIDA ID'), findsOneWidget);
    expect(accountApi.documents.single.originalFilename, 'identity.pdf');
    expect(
      accountApi.requests,
      contains('documents:upload:NIDA ID:identity.pdf:4'),
    );
  });

  testWidgets('notifications profile link shows the unread-count badge', (
    tester,
  ) async {
    final session = AuthSession(
      tokenStorage: _MemoryTokenStorage('customer-token'),
    );
    await session.restoration;
    final accountApi = FakeCustomerAccountApi();
    final notificationsApi = FakeCustomerNotificationsApi()..unreadCount = 7;
    final router = _router(
      session,
      accountApi,
      FakeAccountMediaPicker(),
      notificationsApi: notificationsApi,
    );
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    router.go(AppRoutes.profile);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Notifications'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    final notificationsTile = find.widgetWithText(ListTile, 'Notifications');
    expect(notificationsTile, findsOneWidget);
    expect(
      find.descendant(of: notificationsTile, matching: find.text('7')),
      findsOneWidget,
    );
  });

  testWidgets('login history loads another page on demand', (tester) async {
    final session = AuthSession(
      tokenStorage: _MemoryTokenStorage('customer-token'),
    );
    await session.restoration;
    final accountApi = FakeCustomerAccountApi()
      ..historyPages[1] = PaginatedResult<LoginHistoryItem>(
        items: [
          LoginHistoryItem(
            id: 1,
            event: 'login_success',
            createdAt: DateTime.utc(2026, 1, 1),
          ),
        ],
        currentPage: 1,
        lastPage: 2,
        total: 2,
      )
      ..historyPages[2] = PaginatedResult<LoginHistoryItem>(
        items: [
          LoginHistoryItem(
            id: 2,
            event: 'password_reset',
            createdAt: DateTime.utc(2026, 1, 2),
          ),
        ],
        currentPage: 2,
        lastPage: 2,
        total: 2,
      );
    final router = _router(session, accountApi, FakeAccountMediaPicker());
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    router.go(AppRoutes.loginHistory);
    await tester.pumpAndSettle();

    expect(find.text('Login success'), findsOneWidget);
    await tester.tap(find.text('Load more'));
    await tester.pumpAndSettle();

    expect(find.text('Password reset'), findsOneWidget);
    expect(accountApi.requests, ['history:get:1', 'history:get:2']);
  });
}

GoRouter _router(
  AuthSession session,
  CustomerAccountApi accountApi,
  AccountMediaPicker mediaPicker, {
  CustomerNotificationsApi? notificationsApi,
}) {
  return AppRouter.create(
    authSession: session,
    authApi: FakeAuthApi(),
    accountApi: accountApi,
    mediaPicker: mediaPicker,
    notificationsApi: notificationsApi,
    passwordResetFlow: PasswordResetFlow(),
  );
}

class _MemoryTokenStorage implements TokenStorage {
  _MemoryTokenStorage(this.token);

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
