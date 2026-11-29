import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../localization/app_strings.dart';
import '../../features/notifications/data/customer_notifications_api.dart';
import '../../features/notifications/presentation/notification_center_controller.dart';
import '../auth/auth_session.dart';

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({
    required this.child,
    required this.currentLocation,
    required this.authSession,
    this.notificationsApi,
    super.key,
  });

  final Widget child;
  final String currentLocation;
  final AuthSession authSession;
  final CustomerNotificationsApi? notificationsApi;

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell>
    with WidgetsBindingObserver {
  static const _pollInterval = Duration(seconds: 30);

  NotificationCenterController? _notificationController;
  Timer? _pollTimer;
  bool? _lastAuthenticated;
  bool _isAppActive = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _isAppActive =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    _lastAuthenticated = widget.authSession.isAuthenticated;
    final api = widget.notificationsApi;
    if (api != null) {
      _notificationController = NotificationCenterController(api: api);
      _notificationController!.addListener(_handleNotificationUpdate);
      widget.authSession.addListener(_handleAuthChange);
      if (widget.authSession.isAuthenticated) _startPolling(refreshNow: true);
    }
  }

  @override
  void didUpdateWidget(covariant MainNavigationShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.authSession != widget.authSession ||
        oldWidget.notificationsApi != widget.notificationsApi) {
      oldWidget.authSession.removeListener(_handleAuthChange);
      _pollTimer?.cancel();
      _notificationController?.removeListener(_handleNotificationUpdate);
      _notificationController?.dispose();
      _notificationController = widget.notificationsApi == null
          ? null
          : NotificationCenterController(api: widget.notificationsApi!);
      _lastAuthenticated = widget.authSession.isAuthenticated;
      if (_notificationController != null) {
        _notificationController!.addListener(_handleNotificationUpdate);
        widget.authSession.addListener(_handleAuthChange);
        if (widget.authSession.isAuthenticated) {
          _startPolling(refreshNow: true);
        }
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isAppActive = state == AppLifecycleState.resumed;
    if (state == AppLifecycleState.resumed) {
      _startPolling(refreshNow: true);
    } else {
      _pollTimer?.cancel();
      _pollTimer = null;
    }
  }

  void _handleAuthChange() {
    final authenticated = widget.authSession.isAuthenticated;
    if (authenticated == _lastAuthenticated) return;
    _lastAuthenticated = authenticated;
    if (!authenticated) {
      _pollTimer?.cancel();
      _pollTimer = null;
      _notificationController?.clear();
      return;
    }
    _startPolling(refreshNow: true);
  }

  void _handleNotificationUpdate() {
    if (mounted) setState(() {});
  }

  void _startPolling({required bool refreshNow}) {
    final controller = _notificationController;
    if (controller == null ||
        !_isAppActive ||
        !widget.authSession.isAuthenticated) {
      return;
    }
    if (refreshNow) controller.refresh();
    _pollTimer ??= Timer.periodic(_pollInterval, (_) {
      if (mounted && _isAppActive && widget.authSession.isAuthenticated) {
        controller.refresh();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.authSession.removeListener(_handleAuthChange);
    _pollTimer?.cancel();
    _notificationController?.removeListener(_handleNotificationUpdate);
    _notificationController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final location = widget.currentLocation;
    final selectedIndex = location == '/home'
        ? 0
        : location.startsWith('/accounts') ||
              location.startsWith('/loans') ||
              location.startsWith('/savings')
        ? 1
        : location.startsWith('/repayments') || location.startsWith('/payments')
        ? 2
        : location.startsWith('/loan-applications')
        ? 3
        : 4;
    return NotificationCenterScope(
      controller: _notificationController,
      child: Scaffold(
        body: widget.child,
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.dashboard_outlined),
              selectedIcon: const Icon(Icons.dashboard),
              label: strings.text('Home'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: const Icon(Icons.account_balance_wallet),
              label: strings.text('Accounts'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.receipt_long_outlined),
              selectedIcon: const Icon(Icons.receipt_long),
              label: strings.text('Payments'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.assignment_outlined),
              selectedIcon: const Icon(Icons.assignment),
              label: strings.text('Applications'),
            ),
            _profileDestination(
              _notificationController?.unreadCount ?? 0,
              strings.text('Profile'),
            ),
          ],
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (index) => context.go(
            const [
              '/home',
              '/accounts',
              '/repayments',
              '/loan-applications',
              '/profile',
            ][index],
          ),
        ),
      ),
    );
  }

  NavigationDestination _profileDestination(int unreadCount, String label) {
    Widget icon(IconData value) => Badge(
      isLabelVisible: unreadCount > 0,
      label: LocalizedText(unreadCount > 99 ? '99+' : '$unreadCount'),
      child: Icon(value),
    );

    return NavigationDestination(
      icon: icon(Icons.person_outline),
      selectedIcon: icon(Icons.person),
      label: label,
    );
  }
}
