import 'package:flutter/widgets.dart';

import '../../../core/errors/api_exception.dart';
import '../data/customer_notification.dart';
import '../data/customer_notifications_api.dart';

class NotificationCenterScope
    extends InheritedNotifier<NotificationCenterController> {
  const NotificationCenterScope({
    required NotificationCenterController? controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);

  static NotificationCenterController? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<NotificationCenterScope>()
      ?.notifier;
}

class NotificationCenterController extends ChangeNotifier {
  NotificationCenterController({required this.api});

  final CustomerNotificationsApi api;
  final List<CustomerNotification> _notifications = [];
  final Set<int> _markingRead = {};

  int _currentPage = 1;
  int _lastPage = 1;
  int _unreadCount = 0;
  bool _requestInProgress = false;
  bool _isLoading = false;
  String? _error;
  int _generation = 0;
  int _requestSequence = 0;
  int _activeRequest = 0;

  List<CustomerNotification> get notifications =>
      List.unmodifiable(_notifications);
  int get unreadCount => _unreadCount;
  bool get hasMore => _currentPage < _lastPage;
  bool get isLoading => _isLoading;
  bool get isRequestInProgress => _requestInProgress;
  String? get error => _error;
  bool isMarkingRead(int id) => _markingRead.contains(id);

  Future<void> refresh() async {
    await _loadPage(1, replace: true);
  }

  Future<void> loadMore() async {
    if (!hasMore) return;
    await _loadPage(_currentPage + 1);
  }

  Future<bool> markRead(int notificationId) async {
    if (_requestInProgress || _markingRead.contains(notificationId)) {
      return false;
    }

    _requestInProgress = true;
    final generation = _generation;
    final requestId = _beginRequest();
    _markingRead.add(notificationId);
    _error = null;
    notifyListeners();
    var marked = false;
    try {
      final updated = await api.markRead(notificationId);
      if (generation != _generation) return false;
      final index = _notifications.indexWhere(
        (notification) => notification.id == notificationId,
      );
      if (index >= 0) {
        final wasUnread = !_notifications[index].isRead;
        _notifications[index] = updated;
        if (wasUnread && updated.isRead) {
          _unreadCount = (_unreadCount - 1).clamp(0, _unreadCount).toInt();
        }
      }
      marked = true;
    } catch (error) {
      if (generation == _generation) _error = _message(error);
    } finally {
      if (requestId == _activeRequest) {
        _requestInProgress = false;
        _markingRead.remove(notificationId);
        notifyListeners();
      }
    }
    return marked;
  }

  Future<bool> markAllRead() async {
    if (_requestInProgress || _unreadCount == 0) return false;

    _requestInProgress = true;
    final generation = _generation;
    final requestId = _beginRequest();
    _error = null;
    notifyListeners();
    var marked = false;
    try {
      final updatedCount = await api.markAllRead();
      if (generation != _generation) return false;
      final readAt = DateTime.now();
      for (var index = 0; index < _notifications.length; index++) {
        if (!_notifications[index].isRead) {
          _notifications[index] = _notifications[index].copyWith(
            readAt: readAt,
          );
        }
      }
      _unreadCount = (_unreadCount - updatedCount)
          .clamp(0, _unreadCount)
          .toInt();
      marked = true;
    } catch (error) {
      if (generation == _generation) _error = _message(error);
    } finally {
      if (requestId == _activeRequest) {
        _requestInProgress = false;
        notifyListeners();
      }
    }
    return marked;
  }

  void clear() {
    _generation++;
    _notifications.clear();
    _currentPage = 1;
    _lastPage = 1;
    _unreadCount = 0;
    _error = null;
    _isLoading = false;
    _requestInProgress = false;
    _markingRead.clear();
    notifyListeners();
  }

  Future<void> _loadPage(int page, {bool replace = false}) async {
    if (_requestInProgress || (!replace && !hasMore)) return;

    _requestInProgress = true;
    final generation = _generation;
    final requestId = _beginRequest();
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await api.getNotifications(page: page);
      if (generation != _generation) return;
      if (replace) {
        _notifications
          ..clear()
          ..addAll(result.items);
      } else {
        final existingIds = _notifications.map((item) => item.id).toSet();
        _notifications.addAll(
          result.items.where((item) => !existingIds.contains(item.id)),
        );
      }
      _currentPage = result.currentPage;
      _lastPage = result.lastPage;
      _unreadCount = result.unreadCount;
    } catch (error) {
      if (generation == _generation) _error = _message(error);
    } finally {
      if (requestId == _activeRequest) {
        _requestInProgress = false;
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  int _beginRequest() {
    _activeRequest = ++_requestSequence;
    return _activeRequest;
  }

  String _message(Object error) => error is ApiException
      ? error.message
      : 'Unable to load notifications. Please try again.';
}
