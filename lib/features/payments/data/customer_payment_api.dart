import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../core/errors/api_exception.dart';
import '../../../core/network/api_client.dart';
import 'payment_models.dart';

abstract interface class CustomerPaymentApi {
  Future<PaymentInstructions> getInstructions(int loanId);

  Future<void> requestControlNumber(int loanId);

  Future<PaymentStatus> getStatus(int loanId);

  Future<Uint8List> getReceipt(int repaymentId);

  Future<Uint8List> getStatement(int loanId);
}

class CustomerPaymentApiService implements CustomerPaymentApi {
  const CustomerPaymentApiService({required this.apiClient});

  final ApiClient apiClient;

  @override
  Future<PaymentInstructions> getInstructions(int loanId) async {
    final response = await apiClient.get<dynamic>(
      'loans/$loanId/control-number',
    );
    final data = _data(response.data);
    return PaymentInstructions.fromJson(_requiredMap(data));
  }

  @override
  Future<void> requestControlNumber(int loanId) async {
    final response = await apiClient.post<dynamic>(
      'loans/$loanId/control-number/request',
    );
    _data(response.data);
  }

  @override
  Future<PaymentStatus> getStatus(int loanId) async {
    final response = await apiClient.get<dynamic>(
      'loans/$loanId/payment-status',
    );
    final data = _data(response.data);
    return PaymentStatus.fromJson(_requiredMap(data));
  }

  @override
  Future<Uint8List> getReceipt(int repaymentId) async {
    final response = await apiClient.get<dynamic>(
      'repayments/$repaymentId/receipt',
      options: Options(responseType: ResponseType.bytes),
    );
    return _pdfBytes(response.data);
  }

  @override
  Future<Uint8List> getStatement(int loanId) async {
    final response = await apiClient.get<dynamic>(
      'loans/$loanId/statement',
      options: Options(responseType: ResponseType.bytes),
    );
    return _pdfBytes(response.data);
  }

  static Map<String, dynamic> _data(Object? value) {
    final envelope = _asMap(value);
    if (envelope == null || envelope['success'] != true) {
      _invalidResponse();
    }
    return _requiredMap(envelope['data']);
  }

  static Uint8List _pdfBytes(Object? value) {
    final bytes = switch (value) {
      Uint8List data => data,
      List<int> data => Uint8List.fromList(data),
      _ => null,
    };
    if (bytes == null ||
        bytes.length < 4 ||
        bytes[0] != 0x25 ||
        bytes[1] != 0x50 ||
        bytes[2] != 0x44 ||
        bytes[3] != 0x46) {
      throw const ApiException(
        type: ApiErrorType.unexpected,
        message: 'The server returned an invalid PDF document.',
      );
    }
    return bytes;
  }

  static Map<String, dynamic> _requiredMap(Object? value) {
    final map = _asMap(value);
    if (map == null) _invalidResponse();
    return map;
  }

  static Map<String, dynamic>? _asMap(Object? value) {
    if (value is! Map) return null;
    return value.map((key, value) => MapEntry(key.toString(), value));
  }

  static Never _invalidResponse() {
    throw const ApiException(
      type: ApiErrorType.unexpected,
      message: 'The service returned an invalid response. Please try again.',
    );
  }
}
