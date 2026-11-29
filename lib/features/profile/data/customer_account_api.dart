import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../core/errors/api_exception.dart';
import '../../../core/network/api_client.dart';
import '../../documents/data/customer_document.dart';
import 'customer_profile.dart';
import 'login_history_item.dart';
import 'paginated_result.dart';

abstract interface class CustomerAccountApi {
  Future<CustomerProfile> getProfile();

  Future<CustomerProfile> updateProfile(Map<String, dynamic> fields);

  Future<PhoneChangeChallenge> startPhoneChange(String phone);

  Future<CustomerProfile> verifyPhoneChange({
    required String phone,
    required String otp,
  });

  Future<String> uploadProfilePhoto({
    required Uint8List bytes,
    required String filename,
  });

  Future<PaginatedResult<CustomerDocument>> getDocuments({int page = 1});

  Future<CustomerDocument> uploadDocument({
    required String documentType,
    required Uint8List bytes,
    required String filename,
    void Function(int sent, int total)? onSendProgress,
  });

  Future<PaginatedResult<LoginHistoryItem>> getLoginHistory({int page = 1});
}

class PhoneChangeChallenge {
  const PhoneChangeChallenge({
    required this.maskedPhone,
    required this.expiresIn,
  });

  final String maskedPhone;
  final int expiresIn;
}

class CustomerAccountApiService implements CustomerAccountApi {
  const CustomerAccountApiService({required this.apiClient});

  static const pageSize = 20;

  final ApiClient apiClient;

  @override
  Future<CustomerProfile> getProfile() async {
    final response = await apiClient.get<dynamic>('me');
    final envelope = _envelope(response.data);
    final data = _asMap(envelope['data']);
    final customer = _asMap(data?['customer']);
    if (customer == null) _invalidResponse();
    final profile = CustomerProfile.fromJson(customer);
    return profile.copyWith(photoUrl: _resolvePhotoUrl(profile.photoUrl));
  }

  @override
  Future<CustomerProfile> updateProfile(Map<String, dynamic> fields) async {
    final response = await apiClient.patch<dynamic>('me', data: fields);
    _envelope(response.data);
    return getProfile();
  }

  @override
  Future<PhoneChangeChallenge> startPhoneChange(String phone) async {
    final response = await apiClient.post<dynamic>(
      'me/phone-change/start',
      data: {'phone': phone},
    );
    final envelope = _envelope(response.data);
    final data = _asMap(envelope['data']);
    final maskedPhone = _optionalString(data?['masked_phone']);
    if (maskedPhone == null) _invalidResponse();
    return PhoneChangeChallenge(
      maskedPhone: maskedPhone,
      expiresIn: _intValue(data?['expires_in']),
    );
  }

  @override
  Future<CustomerProfile> verifyPhoneChange({
    required String phone,
    required String otp,
  }) async {
    final response = await apiClient.post<dynamic>(
      'me/phone-change/verify',
      data: {'phone': phone, 'otp': otp},
    );
    _envelope(response.data);
    return getProfile();
  }

  @override
  Future<String> uploadProfilePhoto({
    required Uint8List bytes,
    required String filename,
  }) async {
    final response = await apiClient.post<dynamic>(
      'me/photo',
      data: FormData.fromMap({
        'photo': MultipartFile.fromBytes(bytes, filename: filename),
      }),
      options: Options(contentType: Headers.multipartFormDataContentType),
    );
    final envelope = _envelope(response.data);
    final data = _asMap(envelope['data']);
    final photoUrl = _optionalString(data?['photo_url']);
    if (photoUrl == null) _invalidResponse();
    return _resolvePhotoUrl(photoUrl)!;
  }

  @override
  Future<PaginatedResult<CustomerDocument>> getDocuments({int page = 1}) async {
    final response = await apiClient.get<dynamic>(
      'me/documents',
      queryParameters: {'page': page, 'per_page': pageSize},
    );
    final envelope = _envelope(response.data);
    return _page(envelope, CustomerDocument.fromJson);
  }

  @override
  Future<CustomerDocument> uploadDocument({
    required String documentType,
    required Uint8List bytes,
    required String filename,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    final response = await apiClient.post<dynamic>(
      'me/documents',
      data: FormData.fromMap({
        'document_type': documentType,
        'file': MultipartFile.fromBytes(bytes, filename: filename),
      }),
      options: Options(contentType: Headers.multipartFormDataContentType),
      onSendProgress: onSendProgress,
    );
    final envelope = _envelope(response.data);
    final data = _asMap(envelope['data']);
    final document = _asMap(data?['document']);
    if (document == null) _invalidResponse();
    return CustomerDocument.fromJson(document);
  }

  @override
  Future<PaginatedResult<LoginHistoryItem>> getLoginHistory({
    int page = 1,
  }) async {
    final response = await apiClient.get<dynamic>(
      'me/login-history',
      queryParameters: {'page': page, 'per_page': pageSize},
    );
    final envelope = _envelope(response.data);
    return _page(envelope, LoginHistoryItem.fromJson);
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

  static String? _optionalString(Object? value) =>
      value is String && value.trim().isNotEmpty ? value : null;

  String? _resolvePhotoUrl(String? value) =>
      value == null ? null : apiClient.resolveAssetUri(value).toString();

  static Never _invalidResponse() {
    throw const ApiException(
      type: ApiErrorType.unexpected,
      message: 'The service returned an invalid response. Please try again.',
    );
  }
}
