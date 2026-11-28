import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/financebase_theme.dart';
import '../../../features/loans/presentation/loan_pages.dart';
import '../../../routing/app_routes.dart';
import '../data/savings_api.dart';
import '../data/savings_models.dart';

class SavingsAccountsPage extends StatelessWidget {
  const SavingsAccountsPage({required this.savingsApi, super.key});

  final SavingsApi savingsApi;

  @override
  Widget build(BuildContext context) {
    return PagedLoanRecordsPage<SavingsAccount>(
      title: 'Savings accounts',
      emptyTitle: 'No savings accounts',
      emptyMessage: 'Savings accounts linked to you will appear here.',
      loadPage: (page) => savingsApi.getAccounts(page: page),
      itemBuilder: (context, account) => _SavingsAccountCard(
        account: account,
        onTap: () => context.push(
          AppRoutes.savingsTransactionsPath(account.id),
          extra: account.accountNumber,
        ),
      ),
    );
  }
}

class SavingsTransactionsPage extends StatelessWidget {
  const SavingsTransactionsPage({
    required this.savingsApi,
    required this.accountId,
    this.accountNumber,
    super.key,
  });

  final SavingsApi savingsApi;
  final int accountId;
  final String? accountNumber;

  @override
  Widget build(BuildContext context) {
    return PagedLoanRecordsPage<SavingsTransaction>(
      title: accountNumber == null
          ? 'Savings transactions'
          : 'Account $accountNumber',
      emptyTitle: 'No transactions yet',
      emptyMessage: 'Transactions for this savings account will appear here.',
      loadPage: (page) =>
          savingsApi.getTransactions(accountId: accountId, page: page),
      itemBuilder: (context, transaction) =>
          _SavingsTransactionCard(transaction: transaction),
    );
  }
}

class _SavingsAccountCard extends StatelessWidget {
  const _SavingsAccountCard({required this.account, required this.onTap});

  final SavingsAccount account;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppSpacing.md),
        title: Text(
          account.accountNumber,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (account.productName != null) Text(account.productName!),
              const SizedBox(height: AppSpacing.xs),
              Text('Status  ${_label(account.status)}'),
              Text('Opened  ${_date(account.openedDate)}'),
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _money(account.balance),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const Text('Balance'),
              ],
            ),
            const SizedBox(width: AppSpacing.xs),
            const Icon(Icons.chevron_right),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}

class _SavingsTransactionCard extends StatelessWidget {
  const _SavingsTransactionCard({required this.transaction});

  final SavingsTransaction transaction;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _label(transaction.transactionType),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  _money(transaction.amount),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text('Date  ${_dateTime(transaction.createdAt)}'),
            Text('Reference  ${transaction.reference}'),
            Text('Balance after  ${_money(transaction.balanceAfter)}'),
            if (transaction.description != null) Text(transaction.description!),
          ],
        ),
      ),
    );
  }
}

String _money(double amount) => amount.toStringAsFixed(2);

String _date(DateTime? value) {
  if (value == null) return 'Not available';
  return '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
}

String _dateTime(DateTime? value) {
  if (value == null) return 'Not available';
  return '${_date(value)} ${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';
}

String _label(String value) => value
    .split(RegExp(r'[_\s]+'))
    .where((part) => part.isNotEmpty)
    .map((part) => '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}')
    .join(' ');
