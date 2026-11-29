import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';

import 'dart:typed_data';

import '../../../core/errors/api_exception.dart';
import '../../../core/network/api_client.dart';
import 'customer_support_models.dart';

abstract interface class CustomerSupportApi {
  Future<List<CustomerSupportTicket>> getTickets();
  Future<CustomerSupportTicket> getTicket(int id);
  Future<CustomerSupportTicket> createTicket({
    required String subject,
    required String category,
    required String message,
    PlatformFile? attachment,
  });
  Future<CustomerSupportTicket> reply({
    required int ticketId,
    required String message,
    PlatformFile? attachment,
  });

  Future<void> saveAttachment({
    required int ticketId,
    required int messageId,
    required String fileName,
  });
}

class CustomerSupportApiService implements CustomerSupportApi {
  const CustomerSupportApiService({required this.apiClient});
  final ApiClient apiClient;

  @override
  Future<List<CustomerSupportTicket>> getTickets() async {
    final response = await apiClient.get<dynamic>('support/tickets');
    final data = _data(response.data);
    final items = data['items'];
    if (items is! List) _invalid();
    return items
        .map((item) => CustomerSupportTicket.fromJson(_map(item)))
        .toList();
  }

  @override
  Future<CustomerSupportTicket> getTicket(int id) async {
    final response = await apiClient.get<dynamic>('support/tickets/$id');
    return CustomerSupportTicket.fromJson(_map(_data(response.data)['ticket']));
  }

  @override
  Future<CustomerSupportTicket> createTicket({
    required String subject,
    required String category,
    required String message,
    PlatformFile? attachment,
  }) async {
    final response = await apiClient.post<dynamic>(
      'support/tickets',
      data: await _formData({
        'subject': subject,
        'category': category,
        'message': message,
      }, attachment),
    );
    return CustomerSupportTicket.fromJson(_map(_data(response.data)['ticket']));
  }

  @override
  Future<CustomerSupportTicket> reply({
    required int ticketId,
    required String message,
    PlatformFile? attachment,
  }) async {
    final response = await apiClient.post<dynamic>(
      'support/tickets/$ticketId/messages',
      data: await _formData({'message': message}, attachment),
    );
    return CustomerSupportTicket.fromJson(_map(_data(response.data)['ticket']));
  }

  @override
  Future<void> saveAttachment({
    required int ticketId,
    required int messageId,
    required String fileName,
  }) async {
    final response = await apiClient.get<List<int>>(
      'support/tickets/$ticketId/messages/$messageId/attachment',
      options: Options(responseType: ResponseType.bytes),
    );
    final bytes = response.data;
    if (bytes == null) _invalid();
    await FilePicker.saveFile(
      fileName: fileName,
      bytes: Uint8List.fromList(bytes),
    );
  }

  Future<FormData> _formData(
    Map<String, Object?> fields,
    PlatformFile? file,
  ) async {
    if (file != null) {
      final length = await file.length();
      if (length == null) {
        throw const ApiException(
          type: ApiErrorType.unexpected,
          message: 'Could not read the selected file. Please choose it again.',
        );
      }
      fields['attachment'] = MultipartFile.fromStream(
        file.readAsByteStream,
        length,
        filename: file.name,
      );
    }
    return FormData.fromMap(fields);
  }

  static Map<String, dynamic> _data(Object? value) {
    final envelope = _map(value);
    if (envelope['success'] != true) _invalid();
    return _map(envelope['data']);
  }

  static Map<String, dynamic> _map(Object? value) {
    if (value is! Map) _invalid();
    return value.map((key, value) => MapEntry(key.toString(), value));
  }

  static Never _invalid() => throw const ApiException(
    type: ApiErrorType.unexpected,
    message: 'The service returned an invalid response. Please try again.',
  );
}
