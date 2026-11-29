import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:financebaseapp/core/auth/auth_session.dart';
import 'package:financebaseapp/core/storage/token_storage.dart';
import 'package:financebaseapp/features/auth/data/password_reset_flow.dart';
import 'package:financebaseapp/features/loans/data/loan_models.dart';
import 'package:financebaseapp/features/profile/data/paginated_result.dart';
import 'package:financebaseapp/routing/app_routes.dart';

import '../../helpers/fake_auth_api.dart';
import '../../helpers/fake_customer_account_api.dart';
import '../../helpers/fake_loan_api.dart';

void main() {
  testWidgets(
    'customer can open loans, details, schedule and loan repayments',
    (tester) async {
      final session = AuthSession(
        tokenStorage: _MemoryTokenStorage('customer-token'),
      );
      await session.restoration;
      final loanApi = FakeLoanApi()
        ..loanPages[1] = _page(
          [_loanSummary(), _otherLoanSummary()],
          page: 1,
          lastPage: 1,
        )
        ..loanDetails[7] = _loanDetail()
        ..schedulePages[1] = _page([_scheduleItem()], page: 1, lastPage: 1)
        ..loanRepaymentPages[1] = _page([_repayment()], page: 1, lastPage: 1);
      final router = _router(session, loanApi);
      addTearDown(router.dispose);
      addTearDown(session.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Accounts').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Loans').last);
      await tester.pumpAndSettle();

      expect(find.text('LN-100'), findsOneWidget);
      expect(find.text('LN-200'), findsOneWidget);
      expect(find.text('800.00'), findsOneWidget);
      expect(find.text('Overdue'), findsOneWidget);
      await tester.tap(find.text('LN-100'));
      await tester.pumpAndSettle();
      expect(find.text('Loan details'), findsOneWidget);
      expect(find.text('1,000.00'), findsNothing);
      expect(find.textContaining('Principal  1000.00'), findsOneWidget);
      await tester.drag(find.byType(ListView).last, const Offset(0, -700));
      await tester.pumpAndSettle();
      expect(find.text('Outstanding balance'), findsOneWidget);
      expect(find.text('Interest'), findsOneWidget);
      expect(find.text('75.00'), findsOneWidget);

      await tester.ensureVisible(find.text('Repayment schedule'));
      await tester.tap(find.text('Repayment schedule'));
      await tester.pumpAndSettle();
      expect(find.text('Installment 1'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('110.00'), findsNWidgets(2));

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Repayment history'));
      await tester.tap(find.text('Repayment history'));
      await tester.pumpAndSettle();
      expect(find.text('PAY-2026-000001'), findsOneWidget);
      expect(find.text('50.00'), findsOneWidget);
      expect(
        loanApi.requests,
        containsAll([
          'loans:1',
          'loan:7',
          'schedule:7:1',
          'loan-repayments:7:1',
        ]),
      );
    },
  );

  testWidgets('all repayment history paginates and refreshes from the API', (
    tester,
  ) async {
    final session = AuthSession(
      tokenStorage: _MemoryTokenStorage('customer-token'),
    );
    await session.restoration;
    final loanApi = FakeLoanApi()
      ..repaymentPages[1] = _page([_repayment()], page: 1, lastPage: 2)
      ..repaymentPages[2] = _page(
        [_repayment(number: 'PAY-2026-000002', loanNumber: 'LN-200')],
        page: 2,
        lastPage: 2,
      );
    final router = _router(session, loanApi);
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Payments').last);
    await tester.pumpAndSettle();
    expect(find.text('PAY-2026-000001'), findsOneWidget);

    await tester.tap(find.text('Load more'));
    await tester.pumpAndSettle();
    expect(find.text('PAY-2026-000002'), findsOneWidget);
    expect(find.text('LN-200'), findsOneWidget);

    await tester.drag(find.byType(ListView).last, const Offset(0, 450));
    await tester.pumpAndSettle();
    expect(loanApi.requests, ['repayments:1', 'repayments:2', 'repayments:1']);
    expect(find.text('PAY-2026-000002'), findsNothing);
  });

  testWidgets('loan list displays empty and recoverable error states', (
    tester,
  ) async {
    final session = AuthSession(
      tokenStorage: _MemoryTokenStorage('customer-token'),
    );
    await session.restoration;
    final loanApi = FakeLoanApi()
      ..loanPages[1] = _page([], page: 1, lastPage: 1);
    final router = _router(session, loanApi);
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accounts').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Loans').last);
    await tester.pumpAndSettle();
    expect(find.text('No loans yet'), findsOneWidget);

    loanApi.error = Exception('offline');
    await tester.tap(find.text('Accounts').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Loans').last);
    await tester.pumpAndSettle();
    expect(
      find.text('Unable to load records. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsOneWidget);
  });
}

GoRouter _router(AuthSession session, FakeLoanApi loanApi) {
  return AppRouter.create(
    authSession: session,
    authApi: FakeAuthApi(),
    accountApi: FakeCustomerAccountApi(),
    loanApi: loanApi,
    mediaPicker: FakeAccountMediaPicker(),
    passwordResetFlow: PasswordResetFlow(),
  );
}

LoanSummary _loanSummary() => LoanSummary(
  id: 7,
  loanNumber: 'LN-100',
  status: 'overdue',
  principalAmount: 1000,
  disbursedAmount: 950,
  term: 6,
  termUnit: 'months',
  repaymentFrequency: 'monthly',
  disbursementDate: DateTime(2026, 11, 15),
  outstandingBalance: 800,
);

LoanSummary _otherLoanSummary() => LoanSummary(
  id: 8,
  loanNumber: 'LN-200',
  status: 'active',
  principalAmount: 500,
  disbursedAmount: 500,
  term: 3,
  termUnit: 'months',
  repaymentFrequency: 'monthly',
  disbursementDate: DateTime(2026, 11, 20),
  outstandingBalance: 250,
);

LoanDetail _loanDetail() => LoanDetail(
  summary: _loanSummary(),
  interestRate: 12.5,
  interestMethod: 'flat',
  interestFrequency: 'monthly',
  gracePeriod: 1,
  firstRepaymentDate: DateTime(2026, 12, 15),
  maturityDate: DateTime(2027, 6, 15),
  totalInterest: 75,
  totalFees: 5,
  totalPenalties: 2,
  totalPaid: 250,
);

RepaymentScheduleItem _scheduleItem() => RepaymentScheduleItem(
  installmentNumber: 1,
  dueDate: DateTime(2026, 12, 15),
  principalDue: 100,
  interestDue: 10,
  feesDue: 0,
  penaltyDue: 0,
  totalDue: 110,
  amountPaid: 0,
  balance: 110,
  status: 'pending',
);

LoanRepaymentItem _repayment({
  String number = 'PAY-2026-000001',
  String loanNumber = 'LN-100',
}) => LoanRepaymentItem(
  id: 1,
  paymentNumber: number,
  loanNumber: loanNumber,
  purpose: 'general',
  purposeLabel: 'Repayment',
  amount: 50,
  principalPaid: 40,
  interestPaid: 10,
  feesPaid: 0,
  penaltyPaid: 0,
  paymentDate: DateTime(2026, 12, 2),
  reference: 'RCPT-1',
  status: 'posted',
);

PaginatedResult<T> _page<T>(
  List<T> items, {
  required int page,
  required int lastPage,
}) => PaginatedResult<T>(
  items: items,
  currentPage: page,
  lastPage: lastPage,
  total: items.length,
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
