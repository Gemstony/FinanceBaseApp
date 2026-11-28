import '../../../core/errors/api_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_api_cache.dart';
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
  const CustomerLoanApiService({required this.apiClient, this.cache});

  static const pageSize = 20;

  final ApiClient apiClient;
  final SecureApiCache? cache;

  @override
  Future<PaginatedResult<LoanSummary>> getLoans({int page = 1}) async {
    return _requestPage(
      'loans?page=$page&per_page=$pageSize',
      () => apiClient.get<dynamic>(
        'loans',
        queryParameters: {'page': page, 'per_page': pageSize},
      ),
      LoanSummary.fromJson,
    );
  }

  @override
  Future<LoanDetail> getLoan(int loanId) async {
    final endpoint = 'loans/$loanId';
    try {
      final response = await apiClient.get<dynamic>(endpoint);
      await _cacheResponse(endpoint, response.data);
      return _loanDetail(response.data);
    } on ApiException catch (exception) {
      if (!_canUseCache(exception)) rethrow;
      final cached = await _readCache(endpoint);
      if (cached == null) rethrow;
      return _loanDetail(cached.payload, isStale: true);
    }
  }

  LoanDetail _loanDetail(Object? response, {bool isStale = false}) {
    final data = _asMap(_envelope(response)['data']);
    final loan = _asMap(data?['loan']);
    if (loan == null) _invalidResponse();
    return LoanDetail.fromJson(loan, isStale: isStale);
  }

  @override
  Future<PaginatedResult<RepaymentScheduleItem>> getSchedule({
    required int loanId,
    int page = 1,
  }) async {
    return _requestPage(
      'loans/$loanId/schedule?page=$page&per_page=$pageSize',
      () => apiClient.get<dynamic>(
        'loans/$loanId/schedule',
        queryParameters: {'page': page, 'per_page': pageSize},
      ),
      RepaymentScheduleItem.fromJson,
    );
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

  Future<PaginatedResult<T>> _requestPage<T>(
    String cacheKey,
    Future<dynamic> Function() request,
    T Function(Map<String, dynamic>) decode,
  ) async {
    try {
      final response = await request();
      await _cacheResponse(cacheKey, response.data);
      return _page(_envelope(response.data), decode);
    } on ApiException catch (exception) {
      if (!_canUseCache(exception)) rethrow;
      final cached = await _readCache(cacheKey);
      if (cached == null) rethrow;
      return _page(_envelope(cached.payload), decode, isStale: true);
    }
  }

  static PaginatedResult<T> _page<T>(
    Map<String, dynamic> envelope,
    T Function(Map<String, dynamic>) decode, {
    bool isStale = false,
  }) {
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
      isStale: isStale,
    );
  }

  Future<void> _cacheResponse(String key, Object? response) async {
    try {
      await cache?.write(key, response);
    } catch (_) {
      // Live API results remain usable if the device cache is unavailable.
    }
  }

  Future<CachedApiResponse?> _readCache(String key) async {
    try {
      return await cache?.read(key);
    } catch (_) {
      return null;
    }
  }

  bool _canUseCache(ApiException exception) =>
      cache != null &&
      (exception.type == ApiErrorType.network ||
          exception.type == ApiErrorType.timeout);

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
