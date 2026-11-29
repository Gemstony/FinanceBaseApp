import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/core/config/app_config.dart';
import 'package:financebaseapp/core/errors/api_exception.dart';
import 'package:financebaseapp/core/network/api_client.dart';
import 'package:financebaseapp/features/notifications/data/customer_notifications_api.dart';

void main() {
  test('loads paginated notifications and sends mark-read requests', () async {
    final dio = Dio();
    final requests = <RequestOptions>[];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          final data = options.method == 'GET'
              ? {
                  'items': [
                    {
                      'id': 7,
                      'type': 'repayment_received',
                      'title': 'Repayment received',
                      'message': 'Your payment was recorded.',
                      'read_at': null,
                      'created_at': '2026-01-02T03:04:05Z',
                    },
                  ],
                }
              : {
                  if (options.data is Map && options.data['mark_all'] == true)
                    'updated_count': 1
                  else
                    'notification': {
                      'id': 7,
                      'type': 'repayment_received',
                      'title': 'Repayment received',
                      'message': 'Your payment was recorded.',
                      'read_at': '2026-01-02T03:05:00Z',
                      'created_at': '2026-01-02T03:04:05Z',
                    },
                };
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: options,
              statusCode: 200,
              data: {
                'success': true,
                'data': data,
                if (options.method == 'GET')
                  'meta': {
                    'current_page': 2,
                    'last_page': 4,
                    'per_page': 20,
                    'total': 68,
                    'unread_count': 3,
                  },
              },
            ),
          );
        },
      ),
    );
    final api = CustomerNotificationsApiService(
      apiClient: ApiClient(
        config: AppConfig.forEnvironment(AppEnvironment.development),
        dio: dio,
      ),
    );

    final page = await api.getNotifications(page: 2);
    final marked = await api.markRead(7);
    final markedAll = await api.markAllRead();

    expect(page.items.single.message, 'Your payment was recorded.');
    expect(page.items.single.createdAt, DateTime.utc(2026, 1, 2, 3, 4, 5));
    expect(page.currentPage, 2);
    expect(page.lastPage, 4);
    expect(page.total, 68);
    expect(page.unreadCount, 3);
    expect(marked.isRead, isTrue);
    expect(markedAll, 1);
    expect(requests.map((request) => request.method), [
      'GET',
      'PATCH',
      'PATCH',
    ]);
    expect(requests.first.uri.path, '/api/v1/notifications');
    expect(requests.first.queryParameters, {'page': 2, 'per_page': 20});
    expect(requests[1].uri.path, '/api/v1/notifications/read');
    expect(requests[1].data, {'notification_id': 7});
    expect(requests[2].data, {'mark_all': true});
  });

  test('rejects an unsuccessful API envelope', () async {
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) => handler.resolve(
          Response<Map<String, dynamic>>(
            requestOptions: options,
            statusCode: 200,
            data: {'success': false, 'message': 'Unavailable'},
          ),
        ),
      ),
    );
    final api = CustomerNotificationsApiService(
      apiClient: ApiClient(
        config: AppConfig.forEnvironment(AppEnvironment.development),
        dio: dio,
      ),
    );

    await expectLater(
      api.getNotifications(),
      throwsA(
        isA<ApiException>().having(
          (exception) => exception.type,
          'type',
          ApiErrorType.unexpected,
        ),
      ),
    );
  });
}
