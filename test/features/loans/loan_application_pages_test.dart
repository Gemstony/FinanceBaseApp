import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:financebaseapp/core/auth/auth_session.dart';
import 'package:financebaseapp/core/errors/api_exception.dart';
import 'package:financebaseapp/core/storage/token_storage.dart';
import 'package:financebaseapp/features/auth/data/password_reset_flow.dart';
import 'package:financebaseapp/features/loans/data/loan_application_models.dart';
import 'package:financebaseapp/features/profile/data/account_media_picker.dart';
import 'package:financebaseapp/features/profile/data/customer_account_api.dart';
import 'package:financebaseapp/routing/app_routes.dart';

import '../../helpers/fake_auth_api.dart';
import '../../helpers/fake_customer_account_api.dart';
import '../../helpers/fake_loan_application_api.dart';

void main() {
  testWidgets('customer applies with an optional official KYC document', (
    tester,
  ) async {
    final session = AuthSession(
      tokenStorage: _MemoryTokenStorage('customer-token'),
    );
    await session.restoration;
    final accountApi = FakeCustomerAccountApi();
    final mediaPicker = FakeAccountMediaPicker()
      ..document = PickedMedia(
        name: 'identity.pdf',
        bytes: Uint8List.fromList([1, 2, 3]),
      );
    final applicationApi = FakeLoanApplicationApi()
      ..products.add(testLoanProduct());
    final router = _router(
      session,
      applicationApi,
      accountApi: accountApi,
      mediaPicker: mediaPicker,
    );
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Applications'));
    await tester.pumpAndSettle();

    expect(find.text('No applications yet'), findsOneWidget);
    expect(find.text('Personal Loan'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -350));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View and apply'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), '1500');
    await tester.enterText(find.byType(TextFormField).at(1), '6');
    await tester.enterText(find.byType(TextFormField).at(2), 'School fees');
    expect(find.text('Check indicative eligibility'), findsNothing);
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), '5000');
    await tester.enterText(find.byType(TextFormField).at(1), '1800');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('not linked to this loan application'),
      findsOneWidget,
    );
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('NIDA ID').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose a KYC document'));
    await tester.pumpAndSettle();
    expect(find.text('identity.pdf'), findsOneWidget);
    await tester.tap(find.text('Upload to KYC documents'));
    await tester.pumpAndSettle();
    expect(
      accountApi.requests,
      contains('documents:upload:NIDA ID:identity.pdf:3'),
    );
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review application'));
    await tester.pumpAndSettle();

    expect(find.text('School fees'), findsOneWidget);
    expect(find.text('5000.00'), findsOneWidget);
    expect(find.text('1800.00'), findsOneWidget);
    expect(find.text('Submitting is not approval.'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit application'));
    await tester.pumpAndSettle();
    expect(find.text('Application received'), findsOneWidget);
    expect(find.textContaining('Current status: Submitted'), findsOneWidget);

    await tester.tap(find.text('View application status'));
    await tester.pumpAndSettle();
    expect(find.text('APP-2026-000001'), findsOneWidget);
    expect(find.text('Current application status'), findsOneWidget);
    expect(find.text('Status history is not available.'), findsNothing);

    applicationApi.updateStatus(1, 'approved');
    await tester.drag(find.byType(ListView).last, const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(find.text('Approved'), findsOneWidget);

    router.go(AppRoutes.loanApplications);
    await tester.pumpAndSettle();
    expect(find.text('APP-2026-000001'), findsOneWidget);
    expect(find.text('Approved'), findsOneWidget);
  });

  testWidgets('draft cancellation is confirmed and refreshes backend state', (
    tester,
  ) async {
    final session = AuthSession(
      tokenStorage: _MemoryTokenStorage('customer-token'),
    );
    await session.restoration;
    final application = _draftApplication();
    final applicationApi = FakeLoanApplicationApi()
      ..detailById[application.id] = application
      ..applications.add(application);
    final router = _router(session, applicationApi);
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    router.go(AppRoutes.loanApplicationDetailPath(application.id));
    await tester.pumpAndSettle();

    expect(find.text('Draft'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel draft'));
    await tester.pumpAndSettle();
    expect(find.text('Cancel draft application?'), findsOneWidget);
    await tester.tap(find.text('Cancel application'));
    await tester.pumpAndSettle();

    expect(applicationApi.requests, contains('cancel:4'));
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Cancel draft'), findsNothing);
  });

  testWidgets('server validation errors are shown before submission confirms', (
    tester,
  ) async {
    final session = AuthSession(
      tokenStorage: _MemoryTokenStorage('customer-token'),
    );
    await session.restoration;
    final applicationApi = FakeLoanApplicationApi()
      ..products.add(testLoanProduct());
    final router = _router(session, applicationApi);
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    router.go(AppRoutes.loanApplicationNewPath(3));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), '1500');
    await tester.enterText(find.byType(TextFormField).at(1), '6');
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), '5000');
    await tester.enterText(find.byType(TextFormField).at(1), '1800');
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review application'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pumpAndSettle();
    applicationApi.error = const ApiException(
      type: ApiErrorType.validation,
      statusCode: 422,
      message: 'Validation failed.',
      validationErrors: {
        'requested_amount': ['The amount exceeds the product maximum.'],
      },
    );
    await tester.tap(find.text('Submit application'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('The amount exceeds the product maximum.'),
      findsOneWidget,
    );
    expect(find.text('Application received'), findsNothing);
  });
}

LoanApplication _draftApplication() => LoanApplication(
  id: 4,
  applicationNumber: 'APP-2026-000004',
  productName: 'Personal Loan',
  requestedAmount: 1000,
  requestedTerm: 6,
  termUnit: 'months',
  purpose: 'Education',
  declaredMonthlyIncome: 5000,
  declaredMonthlyExpenses: 1800,
  status: 'draft',
  applicationDate: DateTime.utc(2026, 11, 29),
  createdAt: DateTime.utc(2026, 11, 29),
);

GoRouter _router(
  AuthSession session,
  FakeLoanApplicationApi applicationApi, {
  CustomerAccountApi? accountApi,
  AccountMediaPicker? mediaPicker,
}) => AppRouter.create(
  authSession: session,
  authApi: FakeAuthApi(),
  accountApi: accountApi ?? FakeCustomerAccountApi(),
  loanApplicationApi: applicationApi,
  mediaPicker: mediaPicker ?? FakeAccountMediaPicker(),
  passwordResetFlow: PasswordResetFlow(),
);

class _MemoryTokenStorage implements TokenStorage {
  _MemoryTokenStorage(this.token);

  String? token;

  @override
  Future<void> deleteToken() async => token = null;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> writeToken(String token) async => this.token = token;
}
