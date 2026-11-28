import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/auth/auth_session.dart';
import '../core/widgets/app_error_state.dart';
import '../core/widgets/app_loading_state.dart';
import '../features/home/presentation/home_page.dart';

abstract final class AppRoutes {
  static const login = '/login';
  static const home = '/home';
  static const loading = '/loading';
}

abstract final class AppRouter {
  static GoRouter create({required AuthSession authSession}) {
    return GoRouter(
      initialLocation: AppRoutes.home,
      refreshListenable: authSession,
      redirect: (context, state) {
        final location = state.matchedLocation;

        if (!authSession.isReady) {
          return location == AppRoutes.loading ? null : AppRoutes.loading;
        }

        if (location == AppRoutes.loading) {
          return authSession.isAuthenticated ? AppRoutes.home : AppRoutes.login;
        }

        if (authSession.isAuthenticated && location == AppRoutes.login) {
          return AppRoutes.home;
        }
        if (!authSession.isAuthenticated && location == AppRoutes.home) {
          return AppRoutes.login;
        }
        return null;
      },
      routes: [
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) => const _LoginPlaceholderPage(),
        ),
        GoRoute(
          path: AppRoutes.home,
          builder: (context, state) => HomePage(onSignOut: authSession.signOut),
        ),
        GoRoute(
          path: AppRoutes.loading,
          builder: (context, state) => const Scaffold(
            body: AppLoadingState(message: 'Restoring your session...'),
          ),
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        body: AppErrorState(
          title: 'Page not found',
          message: 'This screen is unavailable.',
          onRetry: () => context.go(AppRoutes.home),
        ),
      ),
    );
  }
}

class _LoginPlaceholderPage extends StatelessWidget {
  const _LoginPlaceholderPage();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('Customer sign in')));
  }
}
