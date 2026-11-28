import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/auth/auth_session.dart';
import 'core/config/app_config.dart';
import 'core/storage/secure_token_storage.dart';
import 'core/theme/financebase_theme.dart';
import 'routing/app_routes.dart';

class FinanceBaseApp extends StatefulWidget {
  const FinanceBaseApp({required this.config, super.key});

  final AppConfig config;

  @override
  State<FinanceBaseApp> createState() => _FinanceBaseAppState();
}

class _FinanceBaseAppState extends State<FinanceBaseApp> {
  late final AuthSession _authSession;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authSession = AuthSession(tokenStorage: SecureTokenStorage());
    _router = AppRouter.create(authSession: _authSession);
  }

  @override
  void dispose() {
    _router.dispose();
    _authSession.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'FinanceBase',
      debugShowCheckedModeBanner:
          widget.config.environment == AppEnvironment.development,
      theme: FinanceBaseTheme.light,
      darkTheme: FinanceBaseTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: _router,
    );
  }
}
