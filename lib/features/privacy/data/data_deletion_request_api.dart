import '../../../core/errors/api_exception.dart';
import '../../../core/network/api_client.dart';
import 'data_deletion_request.dart';

abstract interface class DataDeletionRequestApi {
  Future<DataDeletionRequest?> getRequest();

  Future<DataDeletionRequest> submitRequest();
}

class DataDeletionRequestApiService implements DataDeletionRequestApi {
  const DataDeletionRequestApiService({required this.apiClient});

  final ApiClient apiClient;

  @override
  Future<DataDeletionRequest?> getRequest() async {
    final response = await apiClient.get<dynamic>('me/data-deletion-request');
    final envelope = _map(response.data);
    final data = _map(envelope?['data']);
    final request = data?['request'];
    if (envelope?['success'] != true || data == null) _invalidResponse();
    return request == null
        ? null
        : DataDeletionRequest.fromJson(_map(request)!);
  }

  @override
  Future<DataDeletionRequest> submitRequest() async {
    final response = await apiClient.post<dynamic>('me/data-deletion-request');
    final envelope = _map(response.data);
    final data = _map(envelope?['data']);
    final request = _map(data?['request']);
    if (envelope?['success'] != true || request == null) _invalidResponse();
    return DataDeletionRequest.fromJson(request);
  }

  static Map<String, dynamic>? _map(Object? value) {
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
