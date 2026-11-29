import 'package:flutter/material.dart';
import 'package:financebaseapp/core/localization/app_strings.dart';

import '../theme/financebase_theme.dart';

class AppLoadingState extends StatelessWidget {
  const AppLoadingState({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          if (message != null) ...[
            const SizedBox(height: AppSpacing.md),
            LocalizedText(message!, textAlign: TextAlign.center),
          ],
        ],
      ),
    );
  }
}
