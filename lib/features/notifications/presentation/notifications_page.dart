import 'package:flutter/material.dart';
import 'package:financebaseapp/core/localization/app_strings.dart';

import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_loading_state.dart';
import 'notification_center_controller.dart';
import '../data/customer_notification.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({required this.controller, super.key});

  final NotificationCenterController controller;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.controller.refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        return Scaffold(
          appBar: AppBar(
            title: const LocalizedText('Notifications'),
            actions: [
              if (controller.unreadCount > 0)
                TextButton(
                  onPressed: controller.isRequestInProgress
                      ? null
                      : controller.markAllRead,
                  child: const LocalizedText('Mark all read'),
                ),
            ],
          ),
          body: _buildBody(controller),
        );
      },
    );
  }

  Widget _buildBody(NotificationCenterController controller) {
    if (controller.isLoading && controller.notifications.isEmpty) {
      return const AppLoadingState(message: 'Loading notifications...');
    }
    if (controller.error != null && controller.notifications.isEmpty) {
      return AppErrorState(
        message: controller.error!,
        onRetry: controller.refresh,
      );
    }
    if (controller.notifications.isEmpty) {
      return RefreshIndicator(
        onRefresh: controller.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(
              height: 400,
              child: AppEmptyState(
                title: 'You are all caught up',
                message: 'New account activity will appear here.',
                icon: Icons.notifications_none_outlined,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < 240 &&
              controller.hasMore &&
              !controller.isRequestInProgress) {
            controller.loadMore();
          }
          return false;
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            if (controller.error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: LocalizedText(
                  controller.error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            for (final notification in controller.notifications)
              _NotificationTile(
                notification: notification,
                isMarkingRead: controller.isMarkingRead(notification.id),
                onMarkRead: controller.isRequestInProgress
                    ? null
                    : () => controller.markRead(notification.id),
              ),
            if (controller.hasMore)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.isMarkingRead,
    required this.onMarkRead,
  });

  final CustomerNotification notification;
  final bool isMarkingRead;
  final VoidCallback? onMarkRead;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: notification.isRead
          ? null
          : colors.primaryContainer.withValues(alpha: 0.38),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: colors.surfaceContainerHighest,
          child: Icon(_iconForType(notification.type), color: colors.primary),
        ),
        title: Row(
          children: [
            Expanded(
              child: LocalizedText(
                notification.titleFor(
                  Localizations.localeOf(context).languageCode,
                ),
                style: TextStyle(
                  fontWeight: notification.isRead
                      ? FontWeight.normal
                      : FontWeight.w700,
                ),
              ),
            ),
            if (!notification.isRead)
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LocalizedText(
                notification.messageFor(
                  Localizations.localeOf(context).languageCode,
                ),
              ),
              const SizedBox(height: 6),
              LocalizedText(
                _dateLabel(notification.createdAt),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        trailing: notification.isRead
            ? const Icon(Icons.done, size: 18)
            : isMarkingRead
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : IconButton(
                tooltip: AppStrings.of(context).text('Mark as read'),
                onPressed: onMarkRead,
                icon: const Icon(Icons.mark_email_read_outlined),
              ),
        isThreeLine: true,
      ),
    );
  }

  static IconData _iconForType(String type) => switch (type) {
    'loan_approved' => Icons.verified_outlined,
    'loan_disbursed' => Icons.account_balance_outlined,
    'repayment_received' => Icons.payments_outlined,
    'overdue_reminder' => Icons.schedule_outlined,
    'application_status_changed' => Icons.assignment_turned_in_outlined,
    _ => Icons.notifications_outlined,
  };

  static String _dateLabel(DateTime? date) {
    if (date == null) return 'Date unavailable';
    final local = date.toLocal();
    final datePart =
        '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour < 12 ? 'AM' : 'PM';
    return '$datePart · $hour:$minute $period';
  }
}
