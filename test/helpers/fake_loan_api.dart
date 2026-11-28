import 'package:financebaseapp/features/loans/data/loan_api.dart';
import 'package:financebaseapp/features/loans/data/loan_models.dart';
import 'package:financebaseapp/features/profile/data/paginated_result.dart';

class FakeLoanApi implements LoanApi {
  final requests = <String>[];
  final loanPages = <int, PaginatedResult<LoanSummary>>{};
  final schedulePages = <int, PaginatedResult<RepaymentScheduleItem>>{};
  final loanRepaymentPages = <int, PaginatedResult<LoanRepaymentItem>>{};
  final repaymentPages = <int, PaginatedResult<LoanRepaymentItem>>{};
  final loanDetails = <int, LoanDetail>{};
  Object? error;

  @override
  Future<PaginatedResult<LoanSummary>> getLoans({int page = 1}) async {
    requests.add('loans:$page');
    if (error != null) throw error!;
    return loanPages[page] ?? _emptyPage(page);
  }

  @override
  Future<LoanDetail> getLoan(int loanId) async {
    requests.add('loan:$loanId');
    if (error != null) throw error!;
    final loan = loanDetails[loanId];
    if (loan == null) throw StateError('Missing fake loan detail.');
    return loan;
  }

  @override
  Future<PaginatedResult<RepaymentScheduleItem>> getSchedule({
    required int loanId,
    int page = 1,
  }) async {
    requests.add('schedule:$loanId:$page');
    if (error != null) throw error!;
    return schedulePages[page] ?? _emptyPage(page);
  }

  @override
  Future<PaginatedResult<LoanRepaymentItem>> getLoanRepayments({
    required int loanId,
    int page = 1,
  }) async {
    requests.add('loan-repayments:$loanId:$page');
    if (error != null) throw error!;
    return loanRepaymentPages[page] ?? _emptyPage(page);
  }

  @override
  Future<PaginatedResult<LoanRepaymentItem>> getRepayments({
    int page = 1,
  }) async {
    requests.add('repayments:$page');
    if (error != null) throw error!;
    return repaymentPages[page] ?? _emptyPage(page);
  }

  PaginatedResult<T> _emptyPage<T>(int page) => PaginatedResult<T>(
    items: const [],
    currentPage: page,
    lastPage: page,
    total: 0,
  );
}
