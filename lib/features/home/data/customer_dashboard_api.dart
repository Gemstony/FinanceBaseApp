import '../../loans/data/loan_api.dart';
import '../../loans/data/loan_models.dart';
import '../../profile/data/paginated_result.dart';
import '../../savings/data/savings_api.dart';
import '../../savings/data/savings_models.dart';
import '../../../core/errors/api_exception.dart';

abstract interface class DashboardApi {
  Future<DashboardSnapshot> load();
}

class DashboardDue {
  const DashboardDue({
    required this.loanNumber,
    required this.amount,
    required this.status,
    required this.dueDate,
  });

  final String loanNumber;
  final double amount;
  final String status;
  final DateTime dueDate;
}

class DashboardSnapshot {
  const DashboardSnapshot({
    required this.totalOutstanding,
    required this.savingsBalance,
    required this.loanCount,
    required this.savingsAccountCount,
    required this.nextDue,
    required this.warnings,
    required this.isStale,
    required this.hasData,
  });

  final double? totalOutstanding;
  final double? savingsBalance;
  final int? loanCount;
  final int? savingsAccountCount;
  final DashboardDue? nextDue;
  final List<String> warnings;
  final bool isStale;
  final bool hasData;
}

class CustomerDashboardApi implements DashboardApi {
  const CustomerDashboardApi({required this.loanApi, required this.savingsApi});

  final LoanApi loanApi;
  final SavingsApi savingsApi;

  @override
  Future<DashboardSnapshot> load() async {
    final warnings = <String>[];
    final loanData = await _loadAll<LoanSummary>(loanApi.getLoans);
    final savingsData = await _loadAll<SavingsAccount>(savingsApi.getAccounts);

    if (loanData.error != null) {
      warnings.add('Loans: ${loanData.error}');
    }
    if (savingsData.error != null) {
      warnings.add('Savings: ${savingsData.error}');
    }

    DashboardDue? nextDue;
    var scheduleIsStale = false;
    if (loanData.items != null) {
      final payableLoans = loanData.items!
          .where(
            (loan) => {
              'active',
              'overdue',
              'restructured',
            }.contains(loan.status.toLowerCase()),
          )
          .toList(growable: false);
      final dueResults = <_DueResult>[];

      for (var start = 0; start < payableLoans.length; start += 5) {
        final batch = payableLoans.skip(start).take(5);
        final results = await Future.wait(batch.map(_loadNextDue));
        dueResults.addAll(results);
      }

      for (final result in dueResults) {
        scheduleIsStale = scheduleIsStale || result.isStale;
        if (result.error != null) {
          warnings.add('Some repayment schedules could not be refreshed.');
        }
        final due = result.due;
        if (due != null &&
            (nextDue == null || due.dueDate.isBefore(nextDue.dueDate))) {
          nextDue = due;
        }
      }
    }

    final loans = loanData.items;
    final savings = savingsData.items;
    final hasData = loans != null || savings != null;
    return DashboardSnapshot(
      totalOutstanding: loans == null ? null : _sumLoanBalances(loans),
      savingsBalance: savings == null ? null : _sumSavingsBalances(savings),
      loanCount: loans?.length,
      savingsAccountCount: savings?.length,
      nextDue: nextDue,
      warnings: warnings.toSet().toList(growable: false),
      isStale: loanData.isStale || savingsData.isStale || scheduleIsStale,
      hasData: hasData,
    );
  }

  Future<_PagedData<T>> _loadAll<T>(
    Future<PaginatedResult<T>> Function({int page}) loadPage,
  ) async {
    try {
      final firstPage = await loadPage(page: 1);
      final items = [...firstPage.items];
      var isStale = firstPage.isStale;
      for (
        var page = firstPage.currentPage + 1;
        page <= firstPage.lastPage;
        page++
      ) {
        final result = await loadPage(page: page);
        items.addAll(result.items);
        isStale = isStale || result.isStale;
      }
      return _PagedData(items: items, isStale: isStale);
    } catch (error) {
      return _PagedData(error: _safeError(error));
    }
  }

  Future<_DueResult> _loadNextDue(LoanSummary loan) async {
    var isStale = false;
    try {
      for (var page = 1; ; page++) {
        final schedule = await loanApi.getSchedule(loanId: loan.id, page: page);
        isStale = isStale || schedule.isStale;
        for (final installment in schedule.items) {
          if (_hasOutstandingInstallment(installment)) {
            final date = installment.dueDate;
            if (date == null) continue;
            return _DueResult(
              due: DashboardDue(
                loanNumber: loan.loanNumber,
                amount: installment.balance,
                status: installment.status,
                dueDate: date,
              ),
              isStale: isStale,
            );
          }
        }
        if (!schedule.hasMore) {
          return _DueResult(isStale: isStale);
        }
      }
    } catch (error) {
      return _DueResult(error: _safeError(error), isStale: isStale);
    }
  }

  static bool _hasOutstandingInstallment(RepaymentScheduleItem installment) {
    final status = installment.status.toLowerCase();
    return installment.balance > 0 &&
        status != 'paid' &&
        status != 'completed' &&
        status != 'cancelled';
  }

  static double _sumLoanBalances(List<LoanSummary> loans) =>
      _sumInCents(loans.map((loan) => loan.outstandingBalance));

  static double _sumSavingsBalances(List<SavingsAccount> accounts) =>
      _sumInCents(accounts.map((account) => account.balance));

  static double _sumInCents(Iterable<double> values) =>
      values.fold<int>(0, (sum, value) => sum + (value * 100).round()) / 100;

  static String _safeError(Object error) => error is ApiException
      ? error.message
      : 'Unable to refresh this section right now.';
}

class _PagedData<T> {
  const _PagedData({this.items, this.error, this.isStale = false});

  final List<T>? items;
  final String? error;
  final bool isStale;
}

class _DueResult {
  const _DueResult({this.due, this.error, this.isStale = false});

  final DashboardDue? due;
  final String? error;
  final bool isStale;
}
