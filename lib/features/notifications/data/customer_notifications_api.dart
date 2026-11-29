import 'package:dio/dio.dart';

import '../../../core/errors/api_exception.dart';
import '../../../core/network/api_client.dart';
import 'customer_notification.dart';

abstract interface class CustomerNotificationsApi {
  Future<CustomerNotificationPage> getNotifications({int page = 1});

  Future<CustomerNotification> markRead(int notificationId);

  Future<int> markAllRead();
}

class CustomerNotificationsApiService implements CustomerNotificationsApi {
  const CustomerNotificationsApiService({
    required this.apiClient,
    this.languageCode,
  });

  static const pageSize = 20;

  final ApiClient apiClient;
  final String Function()? languageCode;

  @override
  Future<CustomerNotificationPage> getNotifications({int page = 1}) async {
    final response = await apiClient.get<dynamic>(
      'notifications',
      queryParameters: {'page': page, 'per_page': pageSize},
      options: Options(
        headers: {'Accept-Language': languageCode?.call() ?? 'sw'},
      ),
    );
    final envelope = _envelope(response.data);
    final data = _asMap(envelope['data']);
    final meta = _asMap(envelope['meta']);
    final items = data?['items'];
    if (items is! List || meta == null) _invalidResponse();

    return CustomerNotificationPage(
      items: items
          .map((item) => CustomerNotification.fromJson(_requiredMap(item)))
          .toList(growable: false),
      currentPage: _intValue(meta['current_page']),
      lastPage: _intValue(meta['last_page']),
      total: _intValue(meta['total']),
      unreadCount: _intValue(meta['unread_count']),
    );
  }

  @override
  Future<CustomerNotification> markRead(int notificationId) async {
    final response = await apiClient.patch<dynamic>(
      'notifications/read',
      data: {'notification_id': notificationId},
      options: Options(
        headers: {'Accept-Language': languageCode?.call() ?? 'sw'},
      ),
    );
    final envelope = _envelope(response.data);
    final data = _asMap(envelope['data']);
    return CustomerNotification.fromJson(_requiredMap(data?['notification']));
  }

  @override
  Future<int> markAllRead() async {
    final response = await apiClient.patch<dynamic>(
      'notifications/read',
      data: const {'mark_all': true},
    );
    final envelope = _envelope(response.data);
    final data = _asMap(envelope['data']);
    final updatedCount = data?['updated_count'];
    if (updatedCount is! num) _invalidResponse();
    return updatedCount.toInt();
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

  static Map<String, dynamic> _requiredMap(Object? value) {
    final map = _asMap(value);
    if (map == null) _invalidResponse();
    return map;
  }

  static int _intValue(Object? value) => value is num ? value.toInt() : 0;

  static Never _invalidResponse() {
    throw const ApiException(
      type: ApiErrorType.unexpected,
      message: 'The service returned an invalid response. Please try again.',
    );
  }
}
