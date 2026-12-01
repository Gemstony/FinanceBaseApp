import 'dart:async';

import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'l10n/app_localizations.dart';

import 'core/auth/auth_session.dart';
import 'core/config/app_config.dart';
import 'core/config/institution_brand.dart';
import 'core/localization/app_strings.dart';
import 'core/localization/locale_controller.dart';
import 'core/network/api_client.dart';
import 'core/storage/secure_api_cache.dart';
import 'core/storage/secure_token_storage.dart';
import 'core/theme/financebase_theme.dart';
import 'core/version/app_release_policy.dart';
import 'features/auth/data/auth_api_service.dart';
import 'features/auth/data/password_reset_flow.dart';
import 'features/loans/data/loan_api.dart';
import 'features/loans/data/loan_application_api.dart';
import 'features/home/data/customer_dashboard_api.dart';
import 'features/notifications/data/customer_notifications_api.dart';
import 'features/payments/data/customer_payment_api.dart';
import 'features/profile/data/account_media_picker.dart';
import 'features/profile/data/customer_account_api.dart';
import 'features/privacy/data/data_deletion_request_api.dart';
import 'features/savings/data/savings_api.dart';
import 'features/support/data/customer_support_api.dart';
import 'routing/app_routes.dart';

class FinanceBaseApp extends StatefulWidget {
  const FinanceBaseApp({required this.config, super.key});

  final AppConfig config;

  @override
  State<FinanceBaseApp> createState() => _FinanceBaseAppState();
}

class _FinanceBaseAppState extends State<FinanceBaseApp> {
  late final AuthSession _authSession;
  late final AuthApiService _authApi;
  late final CustomerAccountApiService _accountApi;
  late final CustomerLoanApiService _loanApi;
  late final CustomerLoanApplicationApiService _loanApplicationApi;
  late final CustomerSavingsApiService _savingsApi;
  late final CustomerNotificationsApiService _notificationsApi;
  late final CustomerPaymentApiService _paymentApi;
  late final CustomerDashboardApi _dashboardApi;
  late final SecureApiCache _apiCache;
  late final DeviceAccountMediaPicker _mediaPicker;
  late final PasswordResetFlow _passwordResetFlow;
  late final GoRouter _router;
  late final LocaleController _localeController;
  late final AppReleasePolicyController _releasePolicyController;
  late final CustomerSupportApiService _supportApi;
  late final DataDeletionRequestApiService _dataDeletionRequestApi;

  @override
  void initState() {
    super.initState();
    _localeController = LocaleController();
    final tokenStorage = SecureTokenStorage();
    _apiCache = SecureApiCache();
    late final ApiClient apiClient;
    _authSession = AuthSession(
      tokenStorage: tokenStorage,
      validateAccessToken: () async {
        await apiClient.get<void>('me');
      },
    );
    apiClient = ApiClient(
      config: widget.config,
      tokenStorage: tokenStorage,
      onUnauthorized: () async {
        await _authSession.expireSession();
        try {
          await _apiCache.clear();
        } catch (_) {
          // Cache storage failures must not prevent session expiry.
        }
      },
    );
    _authApi = AuthApiService(apiClient: apiClient);
    _accountApi = CustomerAccountApiService(apiClient: apiClient);
    _loanApi = CustomerLoanApiService(apiClient: apiClient, cache: _apiCache);
    _loanApplicationApi = CustomerLoanApplicationApiService(
      apiClient: apiClient,
    );
    _savingsApi = CustomerSavingsApiService(
      apiClient: apiClient,
      cache: _apiCache,
    );
    _notificationsApi = CustomerNotificationsApiService(
      apiClient: apiClient,
      languageCode: () => _localeController.locale.languageCode,
    );
    _supportApi = CustomerSupportApiService(apiClient: apiClient);
    _dataDeletionRequestApi = DataDeletionRequestApiService(
      apiClient: apiClient,
    );
    _releasePolicyController = AppReleasePolicyController(
      loadPolicy: () async {
        final package = await PackageInfo.fromPlatform();
        final platform = switch (defaultTargetPlatform) {
          TargetPlatform.android => 'android',
          TargetPlatform.iOS => 'ios',
          _ => 'android',
        };
        final response = await apiClient.get<dynamic>(
          'app-config',
          queryParameters: {
            'app_version': package.version,
            'platform': platform,
          },
        );
        final envelope = response.data;
        if (envelope is! Map || envelope['success'] != true) {
          throw const FormatException('Invalid app policy response.');
        }
        final data = envelope['data'];
        if (data is! Map) {
          throw const FormatException('Invalid app policy response.');
        }
        return AppReleasePolicy.fromJson(
          data.map((key, value) => MapEntry(key.toString(), value)),
        );
      },
    );
    unawaited(_releasePolicyController.check());
    _paymentApi = CustomerPaymentApiService(apiClient: apiClient);
    _dashboardApi = CustomerDashboardApi(
      loanApi: _loanApi,
      savingsApi: _savingsApi,
    );
    _mediaPicker = DeviceAccountMediaPicker();
    _passwordResetFlow = PasswordResetFlow();
    _router = AppRouter.create(
      authSession: _authSession,
      authApi: _authApi,
      accountApi: _accountApi,
      loanApi: _loanApi,
      loanApplicationApi: _loanApplicationApi,
      savingsApi: _savingsApi,
      notificationsApi: _notificationsApi,
      paymentApi: _paymentApi,
      dashboardApi: _dashboardApi,
      clearCustomerCache: _apiCache.clear,
      mediaPicker: _mediaPicker,
      passwordResetFlow: _passwordResetFlow,
      supportApi: _supportApi,
      dataDeletionRequestApi: _dataDeletionRequestApi,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    _authSession.dispose();
    _localeController.dispose();
    _releasePolicyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _localeController,
      builder: (context, _) => MaterialApp.router(
        title: InstitutionBrand.name,
        debugShowCheckedModeBanner: false,
        theme: FinanceBaseTheme.light,
        darkTheme: FinanceBaseTheme.dark,
        themeMode: ThemeMode.system,
        locale: _localeController.locale,
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          const AppStringsDelegate(),
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: _router,
        builder: (context, child) => LocaleScope(
          controller: _localeController,
          child: AppReleasePolicyGate(
            controller: _releasePolicyController,
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}
