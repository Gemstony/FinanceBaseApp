import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/features/notifications/data/customer_notification.dart';
import 'package:financebaseapp/features/notifications/presentation/notification_center_controller.dart';
import 'package:financebaseapp/features/notifications/presentation/notifications_page.dart';

import '../../helpers/fake_customer_notifications_api.dart';

void main() {
  testWidgets('shows notification details and marks it read after success', (
    tester,
  ) async {
    final api = FakeCustomerNotificationsApi()
      ..notifications.add(
        CustomerNotification(
          id: 4,
          type: 'loan_approved',
          title: 'Loan approved',
          message: 'Your application has been approved.',
          createdAt: DateTime.utc(2026, 1, 2, 3, 4),
        ),
      )
      ..unreadCount = 1;
    final controller = NotificationCenterController(api: api);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(home: NotificationsPage(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Loan approved'), findsOneWidget);
    expect(find.text('Your application has been approved.'), findsOneWidget);
    expect(find.textContaining('2026-01-02'), findsOneWidget);
    expect(find.byTooltip('Mark as read'), findsOneWidget);

    await tester.tap(find.byTooltip('Mark as read'));
    await tester.pumpAndSettle();

    expect(controller.unreadCount, 0);
    expect(find.byTooltip('Mark as read'), findsNothing);
    expect(api.requests, ['list:1', 'read:4']);
  });

  testWidgets('provides empty and retryable error states', (tester) async {
    final api = FakeCustomerNotificationsApi()..error = StateError('offline');
    final controller = NotificationCenterController(api: api);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(home: NotificationsPage(controller: controller)),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Unable to load notifications. Please try again.'),
      findsOneWidget,
    );

    api
      ..error = null
      ..notifications.clear();
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('You are all caught up'), findsOneWidget);
  });
}
