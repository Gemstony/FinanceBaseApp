import 'package:financebaseapp/features/notifications/data/customer_notification.dart';
import 'package:financebaseapp/features/notifications/data/customer_notifications_api.dart';

class FakeCustomerNotificationsApi implements CustomerNotificationsApi {
  final notifications = <CustomerNotification>[];
  final requests = <String>[];
  int unreadCount = 0;
  Object? error;

  @override
  Future<CustomerNotificationPage> getNotifications({int page = 1}) async {
    requests.add('list:$page');
    if (error != null) throw error!;
    return CustomerNotificationPage(
      items: page == 1 ? List.of(notifications) : const [],
      currentPage: page,
      lastPage: 1,
      total: notifications.length,
      unreadCount: unreadCount,
    );
  }

  @override
  Future<CustomerNotification> markRead(int notificationId) async {
    requests.add('read:$notificationId');
    if (error != null) throw error!;
    final index = notifications.indexWhere((item) => item.id == notificationId);
    if (index < 0) throw StateError('Notification not found.');
    final notification = notifications[index];
    if (!notification.isRead) unreadCount--;
    final updated = notification.copyWith(readAt: DateTime.utc(2026, 1, 2));
    notifications[index] = updated;
    return updated;
  }

  @override
  Future<int> markAllRead() async {
    requests.add('read:all');
    if (error != null) throw error!;
    final updatedCount = unreadCount;
    unreadCount = 0;
    for (var index = 0; index < notifications.length; index++) {
      notifications[index] = notifications[index].copyWith(
        readAt: DateTime.utc(2026, 1, 2),
      );
    }
    return updatedCount;
  }
}
