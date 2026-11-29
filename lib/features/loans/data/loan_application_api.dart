import 'dart:math';

import 'package:dio/dio.dart';

import '../../../core/errors/api_exception.dart';
import '../../../core/network/api_client.dart';
import '../../profile/data/paginated_result.dart';
import 'loan_application_models.dart';

abstract interface class LoanApplicationApi {
  Future<List<LoanProduct>> getProducts();

  Future<PaginatedResult<LoanApplication>> getApplications({int page = 1});

  Future<LoanApplication> getApplication(int applicationId);

  Future<LoanApplication> submitApplication({
    required Map<String, dynamic> fields,
    required String idempotencyKey,
  });

  Future<LoanApplication> cancelApplication(int applicationId);
}

class CustomerLoanApplicationApiService implements LoanApplicationApi {
  const CustomerLoanApplicationApiService({required this.apiClient});

  static const pageSize = 20;
  static const _keyAlphabet =
      'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';

  final ApiClient apiClient;

  static String createIdempotencyKey() {
    final random = Random.secure();
    return List.generate(
      32,
      (_) => _keyAlphabet[random.nextInt(_keyAlphabet.length)],
    ).join();
  }

  @override
  Future<List<LoanProduct>> getProducts() async {
    final response = await apiClient.get<dynamic>('loan-products');
    final envelope = _envelope(response.data);
    final data = _asMap(envelope['data']);
    final items = data?['items'];
    if (items is! List) _invalidResponse();
    return items
        .whereType<Map>()
        .map((item) => LoanProduct.fromJson(_asMap(item)!))
        .toList(growable: false);
  }

  @override
  Future<PaginatedResult<LoanApplication>> getApplications({
    int page = 1,
  }) async {
    final response = await apiClient.get<dynamic>(
      'loan-applications',
      queryParameters: {'page': page, 'per_page': pageSize},
    );
    return _page(_envelope(response.data), LoanApplication.fromJson);
  }

  @override
  Future<LoanApplication> getApplication(int applicationId) async {
    final response = await apiClient.get<dynamic>(
      'loan-applications/$applicationId',
    );
    return _application(response.data);
  }

  @override
  Future<LoanApplication> submitApplication({
    required Map<String, dynamic> fields,
    required String idempotencyKey,
  }) async {
    final response = await apiClient.post<dynamic>(
      'loan-applications',
      data: fields,
      options: Options(headers: {'Idempotency-Key': idempotencyKey}),
    );
    return _application(response.data);
  }

  @override
  Future<LoanApplication> cancelApplication(int applicationId) async {
    final response = await apiClient.post<dynamic>(
      'loan-applications/$applicationId/cancel',
    );
    return _application(response.data);
  }

  static LoanApplication _application(Object? response) {
    final envelope = _envelope(response);
    final data = _asMap(envelope['data']);
    final application = _asMap(data?['application']);
    if (application == null) _invalidResponse();
    return LoanApplication.fromJson(application);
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
