import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/features/home/data/customer_dashboard_api.dart';
import 'package:financebaseapp/features/loans/data/loan_api.dart';
import 'package:financebaseapp/features/loans/data/loan_models.dart';
import 'package:financebaseapp/features/profile/data/paginated_result.dart';
import 'package:financebaseapp/features/savings/data/savings_api.dart';
import 'package:financebaseapp/features/savings/data/savings_models.dart';

void main() {
  test(
    'aggregates persisted balances and selects earliest unpaid schedule',
    () async {
      final api = CustomerDashboardApi(
        loanApi: _LoanApi(),
        savingsApi: _SavingsApi(),
      );

      final snapshot = await api.load();

      expect(snapshot.totalOutstanding, 175.5);
      expect(snapshot.savingsBalance, 80.5);
      expect(snapshot.nextDue?.loanNumber, 'LN-001');
      expect(snapshot.nextDue?.amount, 25);
      expect(snapshot.warnings, isEmpty);
    },
  );

  test('keeps available savings data when loan service fails', () async {
    final api = CustomerDashboardApi(
      loanApi: _LoanApi(fail: true),
      savingsApi: _SavingsApi(),
    );

    final snapshot = await api.load();

    expect(snapshot.totalOutstanding, isNull);
    expect(snapshot.savingsBalance, 80.5);
    expect(snapshot.hasData, isTrue);
    expect(snapshot.warnings, isNotEmpty);
  });
}

class _LoanApi implements LoanApi {
  _LoanApi({this.fail = false});

  final bool fail;

  @override
  Future<PaginatedResult<LoanSummary>> getLoans({int page = 1}) async {
    if (fail) throw Exception('network');
    return PaginatedResult(
      items: [
        _loan(id: 1, number: 'LN-001', balance: 100.5),
        _loan(id: 2, number: 'LN-002', balance: 75),
      ],
      currentPage: 1,
      lastPage: 1,
      total: 2,
    );
  }

  @override
  Future<PaginatedResult<RepaymentScheduleItem>> getSchedule({
    required int loanId,
    int page = 1,
  }) async => PaginatedResult(
    items: [
      RepaymentScheduleItem(
        installmentNumber: 1,
        dueDate: DateTime(2026, 12, loanId == 1 ? 4 : 9),
        principalDue: 20,
        interestDue: 5,
        feesDue: 0,
        penaltyDue: 0,
        totalDue: 25,
        amountPaid: 0,
        balance: 25,
        status: 'pending',
      ),
    ],
    currentPage: 1,
    lastPage: 1,
    total: 1,
  );

  @override
  Future<LoanDetail> getLoan(int loanId) => throw UnimplementedError();

  @override
  Future<PaginatedResult<LoanRepaymentItem>> getLoanRepayments({
    required int loanId,
    int page = 1,
  }) => throw UnimplementedError();

  @override
  Future<PaginatedResult<LoanRepaymentItem>> getRepayments({int page = 1}) =>
      throw UnimplementedError();
}

class _SavingsApi implements SavingsApi {
  @override
  Future<PaginatedResult<SavingsAccount>> getAccounts({int page = 1}) async =>
      PaginatedResult(
        items: [
          SavingsAccount(
            id: 1,
            accountNumber: 'SA-001',
            status: 'active',
            balance: 80.5,
          ),
        ],
        currentPage: 1,
        lastPage: 1,
        total: 1,
      );

  @override
  Future<PaginatedResult<SavingsTransaction>> getTransactions({
    required int accountId,
    int page = 1,
  }) => throw UnimplementedError();
}

LoanSummary _loan({
  required int id,
  required String number,
  required double balance,
}) => LoanSummary(
  id: id,
  loanNumber: number,
  status: 'active',
  principalAmount: balance,
  disbursedAmount: balance,
  term: 12,
  termUnit: 'months',
  repaymentFrequency: 'monthly',
  outstandingBalance: balance,
);
