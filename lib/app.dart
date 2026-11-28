import 'package:flutter/material.dart';

import 'core/config/app_config.dart';
import 'routing/app_routes.dart';

class FinanceBaseApp extends StatelessWidget {
  const FinanceBaseApp({required this.config, super.key});

  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FinanceBase',
      debugShowCheckedModeBanner:
          config.environment == AppEnvironment.development,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      initialRoute: AppRoutes.home,
      routes: AppRoutes.routes,
    );
  }
}
