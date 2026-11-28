import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/auth/auth_session.dart';
import '../core/widgets/app_error_state.dart';
import '../core/widgets/app_loading_state.dart';
import '../features/auth/data/auth_api_service.dart';
import '../features/auth/presentation/auth_pages.dart';
import '../features/home/presentation/home_page.dart';

abstract final class AppRoutes {
  static const login = '/login';
  static const register = '/register';
  static const registrationOtp = '/register/verify';
  static const setPassword = '/register/password';
  static const home = '/home';
  static const loading = '/loading';
}

abstract final class AppRouter {
  static GoRouter create({
    required AuthSession authSession,
    required AuthApi authApi,
  }) {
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

        if (location == AppRoutes.registrationOtp &&
            (state.extra is! String ||
                (state.extra as String).trim().isEmpty)) {
          return AppRoutes.register;
        }
        if (location == AppRoutes.setPassword &&
            (state.extra is! String ||
                !RegExp(r'^[a-f0-9]{64}$').hasMatch(state.extra as String))) {
          return AppRoutes.register;
        }

        final isPublicAuthRoute = {
          AppRoutes.login,
          AppRoutes.register,
          AppRoutes.registrationOtp,
          AppRoutes.setPassword,
        }.contains(location);
        if (authSession.isAuthenticated && isPublicAuthRoute) {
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
          builder: (context, state) =>
              LoginPage(authApi: authApi, authSession: authSession),
        ),
        GoRoute(
          path: AppRoutes.register,
          builder: (context, state) => RegistrationStartPage(authApi: authApi),
        ),
        GoRoute(
          path: AppRoutes.registrationOtp,
          builder: (context, state) => RegistrationOtpPage(
            authApi: authApi,
            customerNumber: state.extra! as String,
          ),
        ),
        GoRoute(
          path: AppRoutes.setPassword,
          builder: (context, state) => SetPasswordPage(
            authApi: authApi,
            authSession: authSession,
            registrationToken: state.extra! as String,
          ),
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
