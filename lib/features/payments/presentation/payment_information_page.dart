import 'dart:async';

import 'package:flutter/material.dart';
import 'package:financebaseapp/core/localization/app_strings.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/api_exception.dart';
import '../../../core/config/institution_brand.dart';
import '../../../core/theme/financebase_theme.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_loading_state.dart';
import '../../../routing/app_routes.dart';
import '../data/customer_payment_api.dart';
import '../data/payment_models.dart';
import 'payment_document_actions.dart';

class PaymentInformationPage extends StatefulWidget {
  const PaymentInformationPage({
    required this.paymentApi,
    required this.loanId,
    super.key,
  });

  final CustomerPaymentApi paymentApi;
  final int loanId;

  @override
  State<PaymentInformationPage> createState() => _PaymentInformationPageState();
}

class _PaymentInformationPageState extends State<PaymentInformationPage> {
  PaymentInstructions? _instructions;
  PaymentStatus? _status;
  bool _isLoading = true;
  bool _isRequestingNumber = false;
  bool _controlNumberRequestSent = false;
  bool _statusRequestInProgress = false;
  bool _isCheckingStatus = false;
  bool _statusWindowEnded = false;
  int _pollElapsedSeconds = 0;
  String? _error;
  String? _statusError;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final instructions = await widget.paymentApi.getInstructions(
        widget.loanId,
      );
      if (!mounted) return;
      setState(() => _instructions = instructions);
    } on ApiException catch (exception) {
      if (mounted) setState(() => _error = exception.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unable to load payment information.');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _requestControlNumber() async {
    if (_isRequestingNumber || _controlNumberRequestSent) return;
    setState(() {
      _isRequestingNumber = true;
      _error = null;
    });
    try {
      await widget.paymentApi.requestControlNumber(widget.loanId);
      if (!mounted) return;
      setState(() => _controlNumberRequestSent = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: LocalizedText(
            'Your control-number request was received. Refresh to check availability.',
          ),
        ),
      );
      await _load();
    } on ApiException catch (exception) {
      if (mounted) setState(() => _error = exception.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unable to request a control number.');
      }
    } finally {
      if (mounted) setState(() => _isRequestingNumber = false);
    }
  }

  Future<void> _copyControlNumber(String value) async {
    try {
      await Clipboard.setData(ClipboardData(text: value));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: LocalizedText('Unable to copy the control number.'),
          ),
        );
      }
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: LocalizedText('Control number copied.')),
    );
  }

  void _startStatusCheck() {
    if (_isCheckingStatus || _statusRequestInProgress) return;
    _pollTimer?.cancel();
    setState(() {
      _isCheckingStatus = true;
      _statusWindowEnded = false;
      _pollElapsedSeconds = 0;
      _statusError = null;
    });
    unawaited(_checkStatus());
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _pollElapsedSeconds += 5;
      if (mounted) setState(() {});
      if (_pollElapsedSeconds >= 60) {
        timer.cancel();
        if (mounted) {
          setState(() {
            _isCheckingStatus = false;
            _statusWindowEnded = true;
          });
        }
        return;
      }
      _checkStatus();
    });
  }

  Future<void> _checkStatus() async {
    if (_statusRequestInProgress) return;
    _statusRequestInProgress = true;
    try {
      final status = await widget.paymentApi.getStatus(widget.loanId);
      if (!mounted || _statusWindowEnded) return;
      setState(() {
        _status = status;
        _statusError = null;
      });
      if (status.isFinal) _stopStatusPolling();
    } on ApiException catch (exception) {
      if (mounted) setState(() => _statusError = exception.message);
    } catch (_) {
      if (mounted) {
        setState(() => _statusError = 'Unable to verify payment status.');
      }
    } finally {
      _statusRequestInProgress = false;
    }
  }

  void _stopStatusPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
    if (mounted) setState(() => _isCheckingStatus = false);
  }

  @override
  Widget build(BuildContext context) {
    final instructions = _instructions;
    if (_isLoading && instructions == null) {
      return const Scaffold(
        appBar: _PaymentAppBar(),
        body: AppLoadingState(message: 'Loading payment information...'),
      );
    }
    if (_error != null && instructions == null) {
      return Scaffold(
        appBar: const _PaymentAppBar(),
        body: AppErrorState(message: _error!, onRetry: _load),
      );
    }
    if (instructions == null) {
      return const Scaffold(
        appBar: _PaymentAppBar(),
        body: AppEmptyState(
          title: 'Payment information unavailable',
          message: 'Refresh to try again.',
        ),
      );
    }

    return Scaffold(
      appBar: const _PaymentAppBar(),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            if (_error != null) _InlineError(message: _error!),
            LocalizedText(
              'Pay your loan',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            LocalizedText('Loan ${instructions.loanNumber}'),
            const SizedBox(height: AppSpacing.md),
            _PaymentBalanceCard(amount: instructions.outstandingBalance),
            const SizedBox(height: AppSpacing.md),
            if (instructions.available) ...[
              _ControlNumberCard(
                instructions: instructions,
                onCopy: _copyControlNumber,
              ),
              const SizedBox(height: AppSpacing.md),
              const _PaymentInstructionsCard(),
              const SizedBox(height: AppSpacing.md),
              const _PaymentSecurityCard(),
              const SizedBox(height: AppSpacing.md),
              _PaymentStatusCard(
                status: _status,
                error: _statusError,
                isChecking: _isCheckingStatus,
                windowEnded: _statusWindowEnded,
                secondsRemaining: (60 - _pollElapsedSeconds)
                    .clamp(0, 60)
                    .toInt(),
                onCheck: _startStatusCheck,
              ),
            ] else ...[
              const _NoticeCard(
                message:
                    'Payment instructions are not available for this loan yet.',
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                onPressed: _isRequestingNumber || _controlNumberRequestSent
                    ? null
                    : _requestControlNumber,
                icon: _isRequestingNumber
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.receipt_long_outlined),
                label: LocalizedText(
                  _controlNumberRequestSent
                      ? 'Control number requested'
                      : 'Request control number',
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            PaymentDocumentAction(
              title: 'Loan statement',
              label: 'View loan statement',
              loadDocument: () => widget.paymentApi.getStatement(widget.loanId),
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: () =>
                  context.push(AppRoutes.loanRepaymentsPath(widget.loanId)),
              icon: const Icon(Icons.history),
              label: const LocalizedText('Repayment history and receipts'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _PaymentAppBar();

  @override
  Widget build(BuildContext context) =>
      AppBar(title: const LocalizedText('Make a payment'));

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _PaymentBalanceCard extends StatelessWidget {
  const _PaymentBalanceCard({required this.amount});

  final double? amount;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const LocalizedText('Outstanding loan balance'),
          const SizedBox(height: AppSpacing.xs),
          LocalizedText(
            amount == null ? 'Not available' : amount!.toStringAsFixed(2),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          const LocalizedText(
            'This is the balance returned by your institution, not a separate '
            'installment amount.',
          ),
        ],
      ),
    ),
  );
}

class _ControlNumberCard extends StatelessWidget {
  const _ControlNumberCard({required this.instructions, required this.onCopy});

  final PaymentInstructions instructions;
  final ValueChanged<String> onCopy;

  @override
  Widget build(BuildContext context) {
    final number = instructions.controlNumber;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const LocalizedText('Control number'),
            const SizedBox(height: AppSpacing.xs),
            SelectableText(
              number ?? 'Not available',
              key: const Key('payment-control-number'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (number != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => onCopy(number),
                  icon: const Icon(Icons.copy),
                  label: const LocalizedText('Copy exact number'),
                ),
              ),
            if (instructions.reference != null)
              LocalizedText('Reference: ${instructions.reference}'),
            if (instructions.provider != null)
              LocalizedText('Payment provider: ${instructions.provider}'),
            if (instructions.generatedAt != null)
              LocalizedText(
                'Generated: ${_formatDate(instructions.generatedAt!)}',
              ),
            LocalizedText(
              instructions.expiresAt == null
                  ? 'No expiry information was provided.'
                  : 'Expires: ${_formatDate(instructions.expiresAt!)}',
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentInstructionsCard extends StatelessWidget {
  const _PaymentInstructionsCard();

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: ExpansionTile(
      key: const Key('payment-instructions'),
      leading: const Icon(Icons.receipt_long_outlined),
      title: LocalizedText(
        'How to pay',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      subtitle: const LocalizedText('Choose your payment provider'),
      children: [
        for (final provider in _paymentProviders)
          _ProviderInstructionTile(provider: provider),
      ],
    ),
  );
}

class _ProviderInstructionTile extends StatelessWidget {
  const _ProviderInstructionTile({required this.provider});

  final _PaymentProviderInstructions provider;

  @override
  Widget build(BuildContext context) {
    final steps = [
      if (provider.ussdCode != null) 'Dial ${provider.ussdCode}.',
      ...provider.instructions,
    ];
    return ExpansionTile(
      key: Key('provider-${provider.name}'),
      tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      childrenPadding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.md,
      ),
      title: LocalizedText(provider.name),
      subtitle: LocalizedText(provider.channelLabel),
      children: [
        for (var index = 0; index < steps.length; index++)
          _InstructionLine(number: index + 1, text: steps[index]),
      ],
    );
  }
}

class _InstructionLine extends StatelessWidget {
  const _InstructionLine({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
          child: LocalizedText(
            '$number',
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: LocalizedText(text)),
      ],
    ),
  );
}

class _PaymentSecurityCard extends StatelessWidget {
  const _PaymentSecurityCard();

  @override
  Widget build(BuildContext context) {
    final notes = [
      'Always verify the payment details before confirming.',
      'Keep your payment confirmation SMS for reference.',
      'Never share your mobile money PIN with anyone.',
      'Your loan balance will update after ${InstitutionBrand.name} receives payment confirmation.',
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LocalizedText(
              'Payment security',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final note in notes)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const LocalizedText('•  '),
                    Expanded(child: LocalizedText(note)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PaymentProviderInstructions {
  const _PaymentProviderInstructions({
    required this.name,
    required this.channelLabel,
    required this.instructions,
    this.ussdCode,
  });

  final String name;
  final String channelLabel;
  final String? ussdCode;
  final List<String> instructions;
}

const _paymentProviders = [
  _PaymentProviderInstructions(
    name: 'Mixx by Yas',
    channelLabel: 'USSD: *150*01#',
    ussdCode: '*150*01#',
    instructions: [
      'Select 4 – Lipa Bili.',
      'Select Enter Business Number.',
      'Enter the ClickPesa Merchant Number.',
      'Enter your Loan Control Number.',
      'Enter the repayment amount.',
      'Confirm using your Mixx PIN.',
    ],
  ),
  _PaymentProviderInstructions(
    name: 'Vodacom M-Pesa',
    channelLabel: 'USSD: *150*00#',
    ussdCode: '*150*00#',
    instructions: [
      'Select 4 – Lipa kwa M-Pesa.',
      'Select Enter Business Number.',
      'Enter the ClickPesa Merchant Number.',
      'Enter your Loan Control Number.',
      'Enter the repayment amount.',
      'Confirm using your M-Pesa PIN.',
    ],
  ),
  _PaymentProviderInstructions(
    name: 'Airtel Money',
    channelLabel: 'USSD: *150*60#',
    ussdCode: '*150*60#',
    instructions: [
      'Select 5 – Lipa Bili.',
      'Select Enter Business Number.',
      'Enter the ClickPesa Merchant Number.',
      'Enter your Loan Control Number.',
      'Enter the repayment amount.',
      'Confirm using your Airtel Money PIN.',
    ],
  ),
  _PaymentProviderInstructions(
    name: 'HaloPesa',
    channelLabel: 'USSD: *150*88#',
    ussdCode: '*150*88#',
    instructions: [
      'Select 4 – Lipa Bili.',
      'Select Enter Business Number.',
      'Enter the ClickPesa Merchant Number.',
      'Enter your Loan Control Number.',
      'Enter the repayment amount.',
      'Confirm using your HaloPesa PIN.',
    ],
  ),
  _PaymentProviderInstructions(
    name: 'CRDB Bank',
    channelLabel: 'CRDB App / USSD / Wakala',
    instructions: [
      'Open CRDB SimBanking or CRDB Internet Banking, or visit a CRDB Wakala.',
      'Select Lipia Bili (Bill Payments).',
      'Search for ClickPesa.',
      'Enter your Loan Control Number.',
      'Verify the payment details and amount.',
      'Confirm the transaction using your banking PIN.',
    ],
  ),
];

class _PaymentStatusCard extends StatelessWidget {
  const _PaymentStatusCard({
    required this.status,
    required this.error,
    required this.isChecking,
    required this.windowEnded,
    required this.secondsRemaining,
    required this.onCheck,
  });

  final PaymentStatus? status;
  final String? error;
  final bool isChecking;
  final bool windowEnded;
  final int secondsRemaining;
  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) {
    final label = switch (status?.status) {
      'confirmed' when status!.isConfirmed => 'Payment confirmed',
      'failed' => 'Payment not confirmed — reconciliation required',
      'pending' => 'Payment pending confirmation',
      _ => 'Payment status unknown',
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LocalizedText(
              label,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (status?.lastPayment?.amount != null)
              LocalizedText(
                'Latest provider payment: '
                '${status!.lastPayment!.amount!.toStringAsFixed(2)}',
              ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: LocalizedText(
                  error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (isChecking)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: LocalizedText(
                  "Checking your institution's records. "
                  '$secondsRemaining seconds remaining.',
                ),
              ),
            if (windowEnded)
              const Padding(
                padding: EdgeInsets.only(top: AppSpacing.sm),
                child: LocalizedText(
                  'Not confirmed within 60 seconds. The payment may still '
                  'be processing; check again later.',
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: isChecking || status?.isFinal == true ? null : onCheck,
              icon: isChecking
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.sync),
              label: LocalizedText(
                isChecking ? 'Checking...' : 'Check payment status',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: LocalizedText(message),
    ),
  );
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: LocalizedText(
      message,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );
}

String _formatDate(DateTime date) {
  final local = date.toLocal();
  return '${local.year.toString().padLeft(4, '0')}-'
      '${local.month.toString().padLeft(2, '0')}-'
      '${local.day.toString().padLeft(2, '0')}';
}
