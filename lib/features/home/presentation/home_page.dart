import 'package:flutter/material.dart';
import 'package:financebaseapp/core/localization/app_strings.dart';

import '../../../core/config/institution_brand.dart';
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
    this.onOpenLoans,
    this.onOpenLoanApplications,
    this.onOpenRepayments,
    this.onOpenSavings,
  });

  final DashboardApi? dashboardApi;
  final Future<void> Function()? onSignOut;
  final VoidCallback? onOpenLoans;
  final VoidCallback? onOpenLoanApplications;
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
        title: LocalizedText(InstitutionBrand.name),
        actions: [
          if (widget.onSignOut != null)
            IconButton(
              tooltip: AppStrings.of(context).text('Sign out'),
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
          LocalizedText(
            'Your financial snapshot',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          LocalizedText(
            'A clear view of the accounts and activity you manage here.',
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
          const SizedBox(height: AppSpacing.md),
          LocalizedText(
            'Quick actions',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: AppSpacing.sm,
            mainAxisSpacing: AppSpacing.sm,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.8,
            children: [
              if (widget.onOpenLoans != null)
                _QuickAction(
                  label: 'Loans',
                  icon: Icons.account_balance_wallet_outlined,
                  onTap: widget.onOpenLoans!,
                ),
              if (widget.onOpenSavings != null)
                _QuickAction(
                  label: 'Savings',
                  icon: Icons.savings_outlined,
                  onTap: widget.onOpenSavings!,
                ),
              if (widget.onOpenRepayments != null)
                _QuickAction(
                  label: 'Payments',
                  icon: Icons.receipt_long_outlined,
                  onTap: widget.onOpenRepayments!,
                ),
              if (widget.onOpenLoanApplications != null)
                _QuickAction(
                  label: 'Applications',
                  icon: Icons.assignment_outlined,
                  onTap: widget.onOpenLoanApplications!,
                ),
            ],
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
            LocalizedText(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: AppSpacing.xs),
            LocalizedText(
              value,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            children: [
              Icon(icon, color: colors.primary),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: LocalizedText(
                  label,
                  style: Theme.of(context).textTheme.titleSmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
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
                  LocalizedText(
                    'Next repayment due',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  LocalizedText(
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
                  LocalizedText(_money(nextDue.amount)),
                  LocalizedText(_label(nextDue.status)),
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
        title: LocalizedText(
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
