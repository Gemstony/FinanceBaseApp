import 'package:flutter/material.dart';
import 'package:financebaseapp/core/localization/app_strings.dart';

import '../../../core/theme/financebase_theme.dart';

class AccountsPage extends StatelessWidget {
  const AccountsPage({
    required this.onOpenLoans,
    required this.onOpenSavings,
    super.key,
  });

  final VoidCallback onOpenLoans;
  final VoidCallback onOpenSavings;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const LocalizedText('Accounts')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          LocalizedText(
            'Your accounts',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          LocalizedText(
            'View your loan and savings records in one place.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _AccountSectionCard(
            icon: Icons.account_balance_outlined,
            title: 'Loans',
            description: 'Balances, repayment schedules and loan activity',
            onTap: onOpenLoans,
          ),
          const SizedBox(height: AppSpacing.md),
          _AccountSectionCard(
            icon: Icons.savings_outlined,
            title: 'Savings',
            description: 'Account balances and savings transactions',
            onTap: onOpenSavings,
          ),
        ],
      ),
    );
  }
}

class _AccountSectionCard extends StatelessWidget {
  const _AccountSectionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        minVerticalPadding: AppSpacing.md,
        leading: CircleAvatar(
          backgroundColor: colors.secondaryContainer,
          foregroundColor: colors.onSecondaryContainer,
          child: Icon(icon),
        ),
        title: LocalizedText(
          title,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: LocalizedText(description),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
        onTap: onTap,
      ),
    );
  }
}
