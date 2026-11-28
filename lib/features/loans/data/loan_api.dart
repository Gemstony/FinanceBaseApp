import '../../../core/errors/api_exception.dart';
import '../../../core/network/api_client.dart';
import '../../profile/data/paginated_result.dart';
import 'loan_models.dart';

abstract interface class LoanApi {
  Future<PaginatedResult<LoanSummary>> getLoans({int page = 1});

  Future<LoanDetail> getLoan(int loanId);

  Future<PaginatedResult<RepaymentScheduleItem>> getSchedule({
    required int loanId,
    int page = 1,
  });

  Future<PaginatedResult<LoanRepaymentItem>> getLoanRepayments({
    required int loanId,
    int page = 1,
  });

  Future<PaginatedResult<LoanRepaymentItem>> getRepayments({int page = 1});
}

class CustomerLoanApiService implements LoanApi {
  const CustomerLoanApiService({required this.apiClient});

  static const pageSize = 20;

  final ApiClient apiClient;

  @override
  Future<PaginatedResult<LoanSummary>> getLoans({int page = 1}) async {
    final response = await apiClient.get<dynamic>(
      'loans',
      queryParameters: {'page': page, 'per_page': pageSize},
    );
    return _page(_envelope(response.data), LoanSummary.fromJson);
  }

  @override
  Future<LoanDetail> getLoan(int loanId) async {
    final response = await apiClient.get<dynamic>('loans/$loanId');
    final data = _asMap(_envelope(response.data)['data']);
    final loan = _asMap(data?['loan']);
    if (loan == null) _invalidResponse();
    return LoanDetail.fromJson(loan);
  }

  @override
  Future<PaginatedResult<RepaymentScheduleItem>> getSchedule({
    required int loanId,
    int page = 1,
  }) async {
    final response = await apiClient.get<dynamic>(
      'loans/$loanId/schedule',
      queryParameters: {'page': page, 'per_page': pageSize},
    );
    return _page(_envelope(response.data), RepaymentScheduleItem.fromJson);
  }

  @override
  Future<PaginatedResult<LoanRepaymentItem>> getLoanRepayments({
    required int loanId,
    int page = 1,
  }) async {
    final response = await apiClient.get<dynamic>(
      'loans/$loanId/repayments',
      queryParameters: {'page': page, 'per_page': pageSize},
    );
    return _page(_envelope(response.data), LoanRepaymentItem.fromJson);
  }

  @override
  Future<PaginatedResult<LoanRepaymentItem>> getRepayments({
    int page = 1,
  }) async {
    final response = await apiClient.get<dynamic>(
      'repayments',
      queryParameters: {'page': page, 'per_page': pageSize},
    );
    return _page(_envelope(response.data), LoanRepaymentItem.fromJson);
  }

  static PaginatedResult<T> _page<T>(
    Map<String, dynamic> envelope,
    T Function(Map<String, dynamic>) decode,
  ) {
    final data = _asMap(envelope['data']);
    final meta = _asMap(envelope['meta']);
    final items = data?['items'];
    if (items is! List || meta == null) _invalidResponse();

    return PaginatedResult<T>(
      items: items
          .whereType<Map>()
          .map((item) => decode(_asMap(item)!))
          .toList(growable: false),
      currentPage: _intValue(meta['current_page']),
      lastPage: _intValue(meta['last_page']),
      total: _intValue(meta['total']),
    );
  }

  static Map<String, dynamic> _envelope(Object? value) {
    final envelope = _asMap(value);
    if (envelope == null || envelope['success'] != true) _invalidResponse();
    return envelope;
  }

  static Map<String, dynamic>? _asMap(Object? value) {
    if (value is! Map) return null;
    return value.map((key, value) => MapEntry(key.toString(), value));
  }

  static int _intValue(Object? value) => value is num ? value.toInt() : 0;

  static Never _invalidResponse() {
    throw const ApiException(
      type: ApiErrorType.unexpected,
      message: 'The service returned an invalid response. Please try again.',
    );
  }
}
