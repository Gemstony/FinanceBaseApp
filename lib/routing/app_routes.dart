import 'package:flutter/material.dart';
import 'package:financebaseapp/core/localization/app_strings.dart';
import 'package:go_router/go_router.dart';

import '../core/auth/auth_session.dart';
import '../core/errors/api_exception.dart';
import '../core/widgets/app_empty_state.dart';
import '../core/widgets/app_error_state.dart';
import '../core/widgets/app_loading_state.dart';
import '../core/widgets/main_navigation_shell.dart';
import '../features/auth/data/auth_api_service.dart';
import '../features/auth/data/password_reset_flow.dart';
import '../features/auth/presentation/auth_pages.dart';
import '../features/documents/presentation/documents_page.dart';
import '../features/home/presentation/home_page.dart';
import '../features/home/presentation/accounts_page.dart';
import '../features/home/data/customer_dashboard_api.dart';
import '../features/loans/data/loan_api.dart';
import '../features/loans/data/loan_application_api.dart';
import '../features/loans/presentation/loan_pages.dart';
import '../features/loans/presentation/loan_application_pages.dart';
import '../features/payments/data/customer_payment_api.dart';
import '../features/payments/presentation/payment_information_page.dart';
import '../features/profile/data/account_media_picker.dart';
import '../features/profile/data/customer_account_api.dart';
import '../features/profile/data/customer_profile.dart';
import '../features/profile/presentation/profile_pages.dart';
import '../features/privacy/data/data_deletion_request_api.dart';
import '../features/privacy/presentation/privacy_policy_page.dart';
import '../features/notifications/data/customer_notifications_api.dart';
import '../features/notifications/presentation/notification_center_controller.dart';
import '../features/notifications/presentation/notifications_page.dart';
import '../features/savings/data/savings_api.dart';
import '../features/savings/presentation/savings_pages.dart';
import '../features/support/data/customer_support_api.dart';
import '../features/support/presentation/support_pages.dart';

abstract final class AppRoutes {
  static const login = '/login';
  static const register = '/register';
  static const registrationOtp = '/register/verify';
  static const setPassword = '/register/password';
  static const forgotPassword = '/forgot-password';
  static const resetOtp = '/reset-password/verify';
  static const newPassword = '/reset-password/new';
  static const home = '/home';
  static const accounts = '/accounts';
  static const profile = '/profile';
  static const profileEdit = '/profile/edit';
  static const documents = '/documents';
  static const documentUpload = '/documents/upload';
  static const loginHistory = '/profile/login-history';
  static const privacyPolicy = '/profile/privacy';
  static const notifications = '/notifications';
  static const support = '/support';
  static const supportTicket = '/support/:ticketId';
  static const loans = '/loans';
  static const loanDetail = '/loans/:loanId';
  static const paymentInformation = '/loans/:loanId/payment';
  static const loanApplications = '/loan-applications';
  static const loanApplicationNew = '/loan-applications/new/:productId';
  static const loanApplicationDetail = '/loan-applications/:applicationId';
  static const loanSchedule = '/loans/:loanId/schedule';
  static const loanRepayments = '/loans/:loanId/repayments';
  static const repayments = '/repayments';
  static const savings = '/savings';
  static const savingsTransactions = '/savings/:accountId/transactions';
  static const loading = '/loading';

  static String loanDetailPath(int loanId) => '/loans/$loanId';

  static String paymentInformationPath(int loanId) => '/loans/$loanId/payment';

  static String loanApplicationNewPath(int productId) =>
      '/loan-applications/new/$productId';

  static String loanApplicationDetailPath(int applicationId) =>
      '/loan-applications/$applicationId';

  static String loanSchedulePath(int loanId) => '/loans/$loanId/schedule';

  static String loanRepaymentsPath(int loanId) => '/loans/$loanId/repayments';

  static String savingsTransactionsPath(int accountId) =>
      '/savings/$accountId/transactions';

  static String supportTicketPath(int ticketId) => '/support/$ticketId';
}

abstract final class AppRouter {
  static GoRouter create({
    required AuthSession authSession,
    required AuthApi authApi,
    required CustomerAccountApi accountApi,
    LoanApi? loanApi,
    LoanApplicationApi? loanApplicationApi,
    SavingsApi? savingsApi,
    CustomerPaymentApi? paymentApi,
    CustomerNotificationsApi? notificationsApi,
    DashboardApi? dashboardApi,
    Future<void> Function()? clearCustomerCache,
    required AccountMediaPicker mediaPicker,
    required PasswordResetFlow passwordResetFlow,
    CustomerSupportApi? supportApi,
    DataDeletionRequestApi? dataDeletionRequestApi,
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
        if (location == AppRoutes.resetOtp &&
            (state.extra is! PasswordResetOtpArgs ||
                (state.extra as PasswordResetOtpArgs).customerNumber
                    .trim()
                    .isEmpty)) {
          return AppRoutes.forgotPassword;
        }
        if (location == AppRoutes.newPassword &&
            !passwordResetFlow.hasResetToken) {
          return AppRoutes.forgotPassword;
        }
        if (location == AppRoutes.profileEdit &&
            state.extra is! CustomerProfile) {
          return AppRoutes.profile;
        }

        final isPublicAuthRoute = {
          AppRoutes.login,
          AppRoutes.register,
          AppRoutes.registrationOtp,
          AppRoutes.setPassword,
          AppRoutes.forgotPassword,
          AppRoutes.resetOtp,
          AppRoutes.newPassword,
        }.contains(location);
        if (authSession.isAuthenticated && isPublicAuthRoute) {
          return AppRoutes.home;
        }
        if (!authSession.isAuthenticated && location == AppRoutes.home) {
          return AppRoutes.login;
        }
        final isCustomerRoute = {
          AppRoutes.profile,
          AppRoutes.accounts,
          AppRoutes.notifications,
          AppRoutes.support,
          AppRoutes.profileEdit,
          AppRoutes.documents,
          AppRoutes.documentUpload,
          AppRoutes.loginHistory,
          AppRoutes.privacyPolicy,
          AppRoutes.loans,
          AppRoutes.loanApplications,
          AppRoutes.repayments,
          AppRoutes.savings,
        }.contains(location);
        if (!authSession.isAuthenticated &&
            (isCustomerRoute ||
                location.startsWith('/support/') ||
                location.startsWith('/loans/') ||
                location.startsWith('/loan-applications/') ||
                location.startsWith('/savings/'))) {
          return AppRoutes.login;
        }
        return null;
      },
      routes: [
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) => LoginPage(
            authApi: authApi,
            authSession: authSession,
            notice: state.extra is String ? state.extra! as String : null,
          ),
        ),
        GoRoute(
          path: AppRoutes.forgotPassword,
          builder: (context, state) => ForgotPasswordPage(
            authApi: authApi,
            resetFlow: passwordResetFlow,
          ),
        ),
        GoRoute(
          path: AppRoutes.resetOtp,
          builder: (context, state) => PasswordResetOtpPage(
            authApi: authApi,
            resetFlow: passwordResetFlow,
            args: state.extra! as PasswordResetOtpArgs,
          ),
        ),
        GoRoute(
          path: AppRoutes.newPassword,
          builder: (context, state) => NewPasswordPage(
            authApi: authApi,
            authSession: authSession,
            resetFlow: passwordResetFlow,
          ),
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
        ShellRoute(
          builder: (context, state, child) => MainNavigationShell(
            currentLocation: state.matchedLocation,
            authSession: authSession,
            notificationsApi: notificationsApi,
            child: child,
          ),
          routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (context, state) => HomePage(
                dashboardApi: dashboardApi,
                onOpenLoans: loanApi == null
                    ? null
                    : () => context.push(AppRoutes.loans),
                onOpenLoanApplications: loanApplicationApi == null
                    ? null
                    : () => context.push(AppRoutes.loanApplications),
                onOpenRepayments: loanApi == null
                    ? null
                    : () => context.push(AppRoutes.repayments),
                onOpenSavings: savingsApi == null
                    ? null
                    : () => context.push(AppRoutes.savings),
                onSignOut: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  var serverSignOutFailed = false;
                  try {
                    await authApi.logout();
                  } on ApiException catch (exception) {
                    serverSignOutFailed =
                        exception.type != ApiErrorType.unauthorized;
                  } catch (_) {
                    serverSignOutFailed = true;
                  }
                  try {
                    await clearCustomerCache?.call();
                  } catch (_) {
                    // Cache cleanup must not prevent local sign-out.
                  }
                  passwordResetFlow.clear();
                  try {
                    await authSession.signOut();
                  } catch (_) {
                    try {
                      await authSession.expireSession();
                    } catch (_) {
                      // Keep the in-memory router unauthenticated after local cleanup errors.
                    }
                  }
                  if (serverSignOutFailed && messenger.mounted) {
                    messenger.showSnackBar(
                      const SnackBar(
                        content: LocalizedText(
                          'Signed out on this device. Reconnect to revoke your server session.',
                        ),
                      ),
                    );
                  }
                },
              ),
            ),
            GoRoute(
              path: AppRoutes.accounts,
              builder: (context, state) => AccountsPage(
                onOpenLoans: () => context.push(AppRoutes.loans),
                onOpenSavings: () => context.push(AppRoutes.savings),
              ),
            ),
            GoRoute(
              path: AppRoutes.profile,
              builder: (context, state) =>
                  ProfilePage(accountApi: accountApi, mediaPicker: mediaPicker),
            ),
            GoRoute(
              path: AppRoutes.profileEdit,
              builder: (context, state) => ProfileEditPage(
                accountApi: accountApi,
                profile: state.extra! as CustomerProfile,
              ),
            ),
            GoRoute(
              path: AppRoutes.documents,
              builder: (context, state) => CustomerDocumentsPage(
                accountApi: accountApi,
                mediaPicker: mediaPicker,
              ),
            ),
            GoRoute(
              path: AppRoutes.documentUpload,
              builder: (context, state) => CustomerDocumentUploadPage(
                accountApi: accountApi,
                mediaPicker: mediaPicker,
              ),
            ),
            GoRoute(
              path: AppRoutes.loginHistory,
              builder: (context, state) =>
                  LoginHistoryPage(accountApi: accountApi),
            ),
            GoRoute(
              path: AppRoutes.privacyPolicy,
              builder: (context, state) =>
                  PrivacyPolicyPage(deletionRequestApi: dataDeletionRequestApi),
            ),
            GoRoute(
              path: AppRoutes.notifications,
              builder: (context, state) {
                final controller = NotificationCenterScope.maybeOf(context);
                return controller == null
                    ? const Scaffold(
                        body: AppEmptyState(
                          title: 'Notifications unavailable',
                          message: 'Notifications are not configured.',
                        ),
                      )
                    : NotificationsPage(controller: controller);
              },
            ),
            if (supportApi != null) ...[
              GoRoute(
                path: AppRoutes.support,
                builder: (context, state) =>
                    SupportTicketsPage(api: supportApi),
              ),
              GoRoute(
                path: AppRoutes.supportTicket,
                builder: (context, state) => SupportTicketPage(
                  api: supportApi,
                  ticketId:
                      int.tryParse(state.pathParameters['ticketId'] ?? '') ??
                      -1,
                ),
              ),
            ],
            if (loanApi != null) ...[
              GoRoute(
                path: AppRoutes.loans,
                builder: (context, state) => LoansPage(loanApi: loanApi),
              ),
              GoRoute(
                path: AppRoutes.loanDetail,
                builder: (context, state) => LoanDetailPage(
                  loanApi: loanApi,
                  paymentApi: paymentApi,
                  loanId:
                      int.tryParse(state.pathParameters['loanId'] ?? '') ?? -1,
                ),
              ),
              GoRoute(
                path: AppRoutes.loanSchedule,
                builder: (context, state) => LoanSchedulePage(
                  loanApi: loanApi,
                  loanId:
                      int.tryParse(state.pathParameters['loanId'] ?? '') ?? -1,
                ),
              ),
              GoRoute(
                path: AppRoutes.loanRepayments,
                builder: (context, state) => LoanRepaymentsPage(
                  loanApi: loanApi,
                  paymentApi: paymentApi,
                  loanId:
                      int.tryParse(state.pathParameters['loanId'] ?? '') ?? -1,
                ),
              ),
              GoRoute(
                path: AppRoutes.repayments,
                builder: (context, state) =>
                    AllRepaymentsPage(loanApi: loanApi, paymentApi: paymentApi),
              ),
            ],
            if (loanApi != null && paymentApi != null)
              GoRoute(
                path: AppRoutes.paymentInformation,
                builder: (context, state) => PaymentInformationPage(
                  paymentApi: paymentApi,
                  loanId:
                      int.tryParse(state.pathParameters['loanId'] ?? '') ?? -1,
                ),
              ),
            if (loanApplicationApi != null) ...[
              GoRoute(
                path: AppRoutes.loanApplications,
                builder: (context, state) =>
                    LoanApplicationsPage(applicationApi: loanApplicationApi),
              ),
              GoRoute(
                path: AppRoutes.loanApplicationNew,
                builder: (context, state) => LoanApplicationWizardPage(
                  applicationApi: loanApplicationApi,
                  accountApi: accountApi,
                  mediaPicker: mediaPicker,
                  productId:
                      int.tryParse(state.pathParameters['productId'] ?? '') ??
                      -1,
                ),
              ),
              GoRoute(
                path: AppRoutes.loanApplicationDetail,
                builder: (context, state) => LoanApplicationDetailPage(
                  applicationApi: loanApplicationApi,
                  applicationId:
                      int.tryParse(
                        state.pathParameters['applicationId'] ?? '',
                      ) ??
                      -1,
                ),
              ),
            ],
            if (savingsApi != null)
              GoRoute(
                path: AppRoutes.savings,
                builder: (context, state) =>
                    SavingsAccountsPage(savingsApi: savingsApi),
              ),
            if (savingsApi != null)
              GoRoute(
                path: AppRoutes.savingsTransactions,
                builder: (context, state) => SavingsTransactionsPage(
                  savingsApi: savingsApi,
                  accountId:
                      int.tryParse(state.pathParameters['accountId'] ?? '') ??
                      -1,
                  accountNumber: state.extra is String
                      ? state.extra! as String
                      : null,
                ),
              ),
          ],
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
