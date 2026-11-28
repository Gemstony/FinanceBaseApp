import '../../../core/errors/api_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_api_cache.dart';
import '../../profile/data/paginated_result.dart';
import 'savings_models.dart';

abstract interface class SavingsApi {
  Future<PaginatedResult<SavingsAccount>> getAccounts({int page = 1});

  Future<PaginatedResult<SavingsTransaction>> getTransactions({
    required int accountId,
    int page = 1,
  });
}

class CustomerSavingsApiService implements SavingsApi {
  const CustomerSavingsApiService({required this.apiClient, this.cache});

  static const pageSize = 20;

  final ApiClient apiClient;
  final SecureApiCache? cache;

  @override
  Future<PaginatedResult<SavingsAccount>> getAccounts({int page = 1}) async {
    return _requestPage(
      'savings?page=$page&per_page=$pageSize',
      () => apiClient.get<dynamic>(
        'savings',
        queryParameters: {'page': page, 'per_page': pageSize},
      ),
      SavingsAccount.fromJson,
    );
  }

  @override
  Future<PaginatedResult<SavingsTransaction>> getTransactions({
    required int accountId,
    int page = 1,
  }) async {
    return _requestPage(
      'savings/$accountId/transactions?page=$page&per_page=$pageSize',
      () => apiClient.get<dynamic>(
        'savings/$accountId/transactions',
        queryParameters: {'page': page, 'per_page': pageSize},
      ),
      SavingsTransaction.fromJson,
    );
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
