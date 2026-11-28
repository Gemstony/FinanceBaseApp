import 'package:flutter/material.dart';

import '../../../core/theme/financebase_theme.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_loading_state.dart';
import '../data/customer_dashboard_api.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.dashboardApi,
    this.onSignOut,
    this.onOpenProfile,
    this.onOpenDocuments,
    this.onOpenLoginHistory,
    this.onOpenLoans,
    this.onOpenRepayments,
    this.onOpenSavings,
  });

  final DashboardApi? dashboardApi;
  final Future<void> Function()? onSignOut;
  final VoidCallback? onOpenProfile;
  final VoidCallback? onOpenDocuments;
  final VoidCallback? onOpenLoginHistory;
  final VoidCallback? onOpenLoans;
  final VoidCallback? onOpenRepayments;
  final VoidCallback? onOpenSavings;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DashboardSnapshot? _snapshot;
  String? _error;
  bool _loading = true;
  bool _requestInProgress = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = widget.dashboardApi;
    if (_requestInProgress || api == null) return;
    _requestInProgress = true;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final snapshot = await api.load();
      if (mounted) setState(() => _snapshot = snapshot);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unable to load your financial overview.');
      }
    } finally {
      _requestInProgress = false;
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FinanceBase'),
        actions: [
          if (widget.onOpenProfile != null)
            IconButton(
              tooltip: 'My profile',
              onPressed: widget.onOpenProfile,
              icon: const Icon(Icons.person_outline),
            ),
          if (widget.onOpenDocuments != null)
            IconButton(
              tooltip: 'KYC documents',
              onPressed: widget.onOpenDocuments,
              icon: const Icon(Icons.folder_open_outlined),
            ),
          if (widget.onOpenLoginHistory != null)
            IconButton(
              tooltip: 'Login history',
              onPressed: widget.onOpenLoginHistory,
              icon: const Icon(Icons.history),
            ),
          if (widget.onOpenLoans != null)
            IconButton(
              tooltip: 'Loans',
              onPressed: widget.onOpenLoans,
              icon: const Icon(Icons.account_balance_wallet_outlined),
            ),
          if (widget.onOpenRepayments != null)
            IconButton(
              tooltip: 'Repayments',
              onPressed: widget.onOpenRepayments,
              icon: const Icon(Icons.receipt_long_outlined),
            ),
          if (widget.onSignOut != null)
            IconButton(
              tooltip: 'Sign out',
              onPressed: widget.onSignOut,
              icon: const Icon(Icons.logout),
            ),
        ],
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (widget.dashboardApi == null) {
      return const AppEmptyState(
        title: 'Dashboard unavailable',
        message: 'Your financial overview is not configured.',
      );
    }
    if (_loading && _snapshot == null) {
      return const AppLoadingState(
        message: 'Loading your financial overview...',
      );
    }
    if (_error != null && _snapshot == null) {
      return AppErrorState(message: _error!, onRetry: _load);
    }

    final snapshot = _snapshot;
    if (snapshot == null || !snapshot.hasData) {
      return RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            if (_error != null)
              AppErrorState(message: _error!, onRetry: _load)
            else
              const SizedBox(
                height: 420,
                child: AppEmptyState(
                  title: 'Financial overview unavailable',
                  message:
                      'Refresh to retry loading your loans and savings data.',
                ),
              ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(
            'Your financial snapshot',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Balances are read from your FinanceBase records.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (snapshot.isStale) ...[
            const SizedBox(height: AppSpacing.md),
            const _DashboardNotice(
              icon: Icons.cloud_off_outlined,
              message:
                  'Offline snapshot: saved data may be up to 24 hours old.',
            ),
          ],
          for (final warning in snapshot.warnings) ...[
            const SizedBox(height: AppSpacing.sm),
            _DashboardNotice(icon: Icons.info_outline, message: warning),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  label: 'Total outstanding',
                  value: snapshot.totalOutstanding == null
                      ? 'Unavailable'
                      : _money(snapshot.totalOutstanding!),
                  icon: Icons.account_balance_wallet_outlined,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _MetricCard(
                  label: 'Savings balance',
                  value: snapshot.savingsBalance == null
                      ? 'Unavailable'
                      : _money(snapshot.savingsBalance!),
                  icon: Icons.savings_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          _MetricCard(
            label: 'Accounts',
            value:
                '${snapshot.loanCount ?? 0} loans · '
                '${snapshot.savingsAccountCount ?? 0} savings',
            icon: Icons.grid_view_rounded,
          ),
          const SizedBox(height: AppSpacing.md),
          _NextDueCard(due: snapshot.nextDue),
          const SizedBox(height: AppSpacing.md),
          if (widget.onOpenSavings != null)
            Card(
              child: ListTile(
                leading: const Icon(Icons.savings_outlined),
                title: const Text('Savings accounts'),
                subtitle: const Text('View account balances and transactions'),
                trailing: const Icon(Icons.chevron_right),
                onTap: widget.onOpenSavings,
              ),
            ),
          if (_loading) const LinearProgressIndicator(),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: AppSpacing.sm),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: AppSpacing.xs),
            Text(value, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      ),
    );
  }
}

class _NextDueCard extends StatelessWidget {
  const _NextDueCard({required this.due});

  final DashboardDue? due;

  @override
  Widget build(BuildContext context) {
    final nextDue = due;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            const Icon(Icons.event_available_outlined),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Next repayment due',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    nextDue == null
                        ? 'No upcoming due date available'
                        : '${nextDue.loanNumber} · ${_date(nextDue.dueDate)}',
                  ),
                ],
              ),
            ),
            if (nextDue != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(_money(nextDue.amount)),
                  Text(_label(nextDue.status)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _DashboardNotice extends StatelessWidget {
  const _DashboardNotice({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: ListTile(
        dense: true,
        leading: Icon(
          icon,
          color: Theme.of(context).colorScheme.onSecondaryContainer,
        ),
        title: Text(
          message,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSecondaryContainer,
          ),
        ),
      ),
    );
  }
}

String _money(double value) => value.toStringAsFixed(2);

String _date(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-'
    '${value.month.toString().padLeft(2, '0')}-'
    '${value.day.toString().padLeft(2, '0')}';

String _label(String value) => value
    .split(RegExp(r'[_\s]+'))
    .where((part) => part.isNotEmpty)
    .map((part) => '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}')
    .join(' ');
