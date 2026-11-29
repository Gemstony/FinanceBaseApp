import 'package:flutter/material.dart';
import 'package:financebaseapp/core/localization/app_strings.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/api_exception.dart';
import '../../../core/theme/financebase_theme.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_loading_state.dart';
import '../../payments/data/customer_payment_api.dart';
import '../../payments/presentation/payment_document_actions.dart';
import '../../../routing/app_routes.dart';
import '../../profile/data/paginated_result.dart';
import '../data/loan_api.dart';
import '../data/loan_models.dart';

class LoansPage extends StatelessWidget {
  const LoansPage({required this.loanApi, super.key});

  final LoanApi loanApi;

  @override
  Widget build(BuildContext context) {
    return PagedLoanRecordsPage<LoanSummary>(
      title: 'My loans',
      emptyTitle: 'No loans yet',
      emptyMessage: 'Loans linked to your customer account will appear here.',
      loadPage: (page) => loanApi.getLoans(page: page),
      itemBuilder: (context, loan) => _LoanSummaryCard(
        loan: loan,
        showChevron: true,
        onTap: () => context.push(AppRoutes.loanDetailPath(loan.id)),
      ),
    );
  }
}

class LoanDetailPage extends StatefulWidget {
  const LoanDetailPage({
    required this.loanApi,
    required this.loanId,
    this.paymentApi,
    super.key,
  });

  final LoanApi loanApi;
  final int loanId;
  final CustomerPaymentApi? paymentApi;

  @override
  State<LoanDetailPage> createState() => _LoanDetailPageState();
}

class _LoanDetailPageState extends State<LoanDetailPage> {
  LoanDetail? _loan;
  bool _isLoading = true;
  bool _requestInProgress = false;
  bool _isStale = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_requestInProgress) return;
    _requestInProgress = true;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final loan = await widget.loanApi.getLoan(widget.loanId);
      if (mounted) {
        setState(() {
          _loan = loan;
          _isStale = loan.isStale;
        });
      }
    } on ApiException catch (exception) {
      if (mounted) setState(() => _error = exception.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unable to load this loan. Please try again.');
      }
    } finally {
      _requestInProgress = false;
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loan = _loan;
    return Scaffold(
      appBar: AppBar(title: const LocalizedText('Loan details')),
      body: _isLoading && loan == null
          ? const AppLoadingState(message: 'Loading loan details...')
          : loan == null
          ? AppErrorState(
              message: _error ?? 'This loan is unavailable.',
              onRetry: _load,
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  if (_error != null) _InlineRefreshError(message: _error!),
                  if (_isStale)
                    const _InlineRefreshError(
                      message: 'Offline snapshot: saved loan details may be up to 24 hours old.',
                    ),
                  _LoanSummaryCard(loan: loan.summary),
                  const SizedBox(height: AppSpacing.md),
                  _InfoCard(
                    title: 'Loan terms',
                    rows: [
                      _InfoRow(
                        label: 'Term',
                        value:
                            '${loan.summary.term} ${_label(loan.summary.termUnit)}',
                      ),
                      _InfoRow(
                        label: 'Repayment frequency',
                        value: _label(loan.summary.repaymentFrequency),
                      ),
                      _InfoRow(
                        label: 'Interest rate',
                        value: '${loan.interestRate.toStringAsFixed(2)}%',
                      ),
                      _InfoRow(
                        label: 'Interest method',
                        value: _label(loan.interestMethod),
                      ),
                      _InfoRow(
                        label: 'Interest frequency',
                        value: _label(loan.interestFrequency),
                      ),
                      _InfoRow(
                        label: 'Grace period',
                        value: '${loan.gracePeriod}',
                      ),
                      _InfoRow(
                        label: 'Disbursement date',
                        value: _formatDate(loan.summary.disbursementDate),
                      ),
                      _InfoRow(
                        label: 'First repayment',
                        value: _formatDate(loan.firstRepaymentDate),
                      ),
                      _InfoRow(
                        label: 'Maturity date',
                        value: _formatDate(loan.maturityDate),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _InfoCard(
                    title: 'Loan balances',
                    rows: [
                      _InfoRow(
                        label: 'Principal',
                        value: _money(loan.summary.principalAmount),
                      ),
                      _InfoRow(
                        label: 'Disbursed',
                        value: loan.summary.disbursedAmount == null
                            ? 'Not available'
                            : _money(loan.summary.disbursedAmount!),
                      ),
                      _InfoRow(
                        label: 'Interest',
                        value: _money(loan.totalInterest),
                      ),
                      _InfoRow(label: 'Fees', value: _money(loan.totalFees)),
                      _InfoRow(
                        label: 'Penalties',
                        value: _money(loan.totalPenalties),
                      ),
                      _InfoRow(
                        label: 'Total paid',
                        value: _money(loan.totalPaid),
                      ),
                      _InfoRow(
                        label: 'Outstanding balance',
                        value: _money(loan.summary.outstandingBalance),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.calendar_month_outlined),
                          title: const LocalizedText('Repayment schedule'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.push(
                            AppRoutes.loanSchedulePath(widget.loanId),
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.receipt_long_outlined),
                          title: const LocalizedText('Repayment history'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.push(
                            AppRoutes.loanRepaymentsPath(widget.loanId),
                          ),
                        ),
                        if (widget.paymentApi != null) ...[
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.payments_outlined),
                            title: const LocalizedText('Make a payment'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => context.push(
                              AppRoutes.paymentInformationPath(widget.loanId),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class LoanSchedulePage extends StatelessWidget {
  const LoanSchedulePage({
    required this.loanApi,
    required this.loanId,
    super.key,
  });

  final LoanApi loanApi;
  final int loanId;

  @override
  Widget build(BuildContext context) {
    return PagedLoanRecordsPage<RepaymentScheduleItem>(
      title: 'Repayment schedule',
      emptyTitle: 'No schedule available',
      emptyMessage: 'No repayment installments are available for this loan.',
      loadPage: (page) => loanApi.getSchedule(loanId: loanId, page: page),
      itemBuilder: (context, item) => _ScheduleCard(item: item),
    );
  }
}

class LoanRepaymentsPage extends StatelessWidget {
  const LoanRepaymentsPage({
    required this.loanApi,
    required this.loanId,
    this.paymentApi,
    super.key,
  });

  final LoanApi loanApi;
  final int loanId;
  final CustomerPaymentApi? paymentApi;

  @override
  Widget build(BuildContext context) {
    return PagedLoanRecordsPage<LoanRepaymentItem>(
      title: 'Loan repayments',
      emptyTitle: 'No repayments yet',
      emptyMessage: 'Posted repayments for this loan will appear here.',
      loadPage: (page) => loanApi.getLoanRepayments(loanId: loanId, page: page),
      itemBuilder: (context, item) =>
          _RepaymentCard(item: item, paymentApi: paymentApi),
    );
  }
}

class AllRepaymentsPage extends StatelessWidget {
  const AllRepaymentsPage({required this.loanApi, this.paymentApi, super.key});

  final LoanApi loanApi;
  final CustomerPaymentApi? paymentApi;

  @override
  Widget build(BuildContext context) {
    return PagedLoanRecordsPage<LoanRepaymentItem>(
      title: 'All repayments',
      emptyTitle: 'No repayments yet',
      emptyMessage: 'Posted repayments across your loans will appear here.',
      loadPage: (page) => loanApi.getRepayments(page: page),
      itemBuilder: (context, item) =>
          _RepaymentCard(item: item, paymentApi: paymentApi),
    );
  }
}

class PagedLoanRecordsPage<T> extends StatefulWidget {
  const PagedLoanRecordsPage({
    required this.title,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.loadPage,
    required this.itemBuilder,
    super.key,
  });

  final String title;
  final String emptyTitle;
  final String emptyMessage;
  final Future<PaginatedResult<T>> Function(int page) loadPage;
  final Widget Function(BuildContext context, T item) itemBuilder;

  @override
  State<PagedLoanRecordsPage<T>> createState() =>
      _PagedLoanRecordsPageState<T>();
}

class _PagedLoanRecordsPageState<T> extends State<PagedLoanRecordsPage<T>> {
  final _items = <T>[];
  int _page = 0;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = false;
  bool _requestInProgress = false;
  bool _isStale = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load(reset: true);
  }

  Future<void> _load({bool reset = false}) async {
    if (_requestInProgress) return;
    _requestInProgress = true;
    if (mounted) {
      setState(() {
        if (reset) {
          _isLoading = true;
        } else {
          _isLoadingMore = true;
        }
        _error = null;
      });
    }
    try {
      final result = await widget.loadPage(reset ? 1 : _page + 1);
      if (!mounted) return;
      setState(() {
        if (reset) _items.clear();
        _items.addAll(result.items);
        _page = result.currentPage;
        _hasMore = result.hasMore;
        _isStale = result.isStale;
      });
    } on ApiException catch (exception) {
      if (mounted) setState(() => _error = exception.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unable to load records. Please try again.');
      }
    } finally {
      _requestInProgress = false;
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: LocalizedText(widget.title)),
      body: _isLoading && _items.isEmpty
          ? const AppLoadingState(message: 'Loading...')
          : _error != null && _items.isEmpty
          ? AppErrorState(message: _error!, onRetry: () => _load(reset: true))
          : RefreshIndicator(
              onRefresh: () => _load(reset: true),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  if (_error != null)
                    _InlineRefreshError(
                      message: 'Refresh failed: $_error. Showing loaded data.',
                      onRetry: () => _load(reset: true),
                    ),
                  if (_isStale)
                    const _InlineRefreshError(
                      message: 'Offline snapshot: saved records may be up to 24 hours old.',
                    ),
                  if (_items.isEmpty)
                    SizedBox(
                      height: 320,
                      child: AppEmptyState(
                        title: widget.emptyTitle,
                        message: widget.emptyMessage,
                        icon: Icons.account_balance_wallet_outlined,
                      ),
                    ),
                  for (final item in _items) widget.itemBuilder(context, item),
                  if (_hasMore) ...[
                    const SizedBox(height: AppSpacing.sm),
                    OutlinedButton.icon(
                      onPressed: _isLoadingMore ? null : () => _load(),
                      icon: _isLoadingMore
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.expand_more),
                      label: LocalizedText(
                        _isLoadingMore ? 'Loading more...' : 'Load more',
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

class _LoanSummaryCard extends StatelessWidget {
  const _LoanSummaryCard({
    required this.loan,
    this.onTap,
    this.showChevron = false,
  });

  final LoanSummary loan;
  final VoidCallback? onTap;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppSpacing.md),
        title: LocalizedText(
          loan.loanNumber,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StatusChip(status: loan.status),
              const SizedBox(height: AppSpacing.sm),
              LocalizedText('Principal  ${_money(loan.principalAmount)}'),
              LocalizedText('Term  ${loan.term} ${_label(loan.termUnit)}'),
              LocalizedText(
                'Repayment  ${_label(loan.repaymentFrequency)}'
                ' · ${_formatDate(loan.disbursementDate)}',
              ),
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
                LocalizedText(
                  _money(loan.outstandingBalance),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const LocalizedText('Outstanding'),
              ],
            ),
            if (showChevron) ...[
              const SizedBox(width: AppSpacing.xs),
              const Icon(Icons.chevron_right),
            ],
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({required this.item});

  final RepaymentScheduleItem item;

  @override
  Widget build(BuildContext context) {
    return _InfoCard(
      title: 'Installment ${item.installmentNumber}',
      trailing: _StatusChip(status: item.status),
      rows: [
        _InfoRow(label: 'Due date', value: _formatDate(item.dueDate)),
        _InfoRow(label: 'Amount due', value: _money(item.totalDue)),
        _InfoRow(label: 'Amount paid', value: _money(item.amountPaid)),
        _InfoRow(label: 'Balance', value: _money(item.balance)),
      ],
    );
  }
}

class _RepaymentCard extends StatelessWidget {
  const _RepaymentCard({required this.item, this.paymentApi});

  final LoanRepaymentItem item;
  final CustomerPaymentApi? paymentApi;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _InfoCard(
          title: item.paymentNumber,
          trailing: _StatusChip(status: item.status),
          rows: [
            if (item.loanNumber != null)
              _InfoRow(label: 'Loan', value: item.loanNumber!),
            _InfoRow(label: 'Purpose', value: item.purposeLabel),
            _InfoRow(
              label: 'Payment date',
              value: _formatDate(item.paymentDate),
            ),
            _InfoRow(label: 'Amount', value: _money(item.amount)),
            if (item.reference != null)
              _InfoRow(label: 'Reference', value: item.reference!),
          ],
        ),
        if (paymentApi != null && item.status == 'posted')
          PaymentDocumentAction(
            title: 'Payment receipt',
            label: 'View receipt',
            loadDocument: () => paymentApi!.getReceipt(item.id),
          ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.rows, this.trailing});

  final String title;
  final List<_InfoRow> rows;
  final Widget? trailing;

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
                  child: LocalizedText(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final row in rows) row,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: LocalizedText(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Flexible(child: LocalizedText(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isOverdue = status.toLowerCase() == 'overdue';
    final isCompleted = {
      'paid',
      'completed',
      'closed',
    }.contains(status.toLowerCase());
    final color = isOverdue
        ? colors.error
        : isCompleted
        ? colors.tertiary
        : colors.primary;
    return Chip(
      visualDensity: VisualDensity.compact,
      label: LocalizedText(_label(status)),
      labelStyle: TextStyle(color: color),
      side: BorderSide(color: color.withValues(alpha: 0.35)),
      backgroundColor: color.withValues(alpha: 0.08),
    );
  }
}

class _InlineRefreshError extends StatelessWidget {
  const _InlineRefreshError({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: ListTile(
        leading: Icon(
          Icons.cloud_off_outlined,
          color: Theme.of(context).colorScheme.onErrorContainer,
        ),
        title: LocalizedText(
          message,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onErrorContainer,
          ),
        ),
        trailing: onRetry == null
            ? null
            : IconButton(
                tooltip: AppStrings.of(context).text('Retry'),
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
              ),
      ),
    );
  }
}

String _money(double value) => value.toStringAsFixed(2);

String _formatDate(DateTime? date) {
  if (date == null) return 'Not available';
  return '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

String _label(String value) {
  if (value.isEmpty) return 'Not specified';
  return value
      .split(RegExp(r'[_\s]+'))
      .where((part) => part.isNotEmpty)
      .map(
        (part) => '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}',
      )
      .join(' ');
}
