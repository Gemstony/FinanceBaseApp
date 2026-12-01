import 'package:flutter/material.dart';

import '../../../core/errors/api_exception.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/widgets/app_loading_state.dart';
import '../data/data_deletion_request.dart';
import '../data/data_deletion_request_api.dart';

class PrivacyPolicyPage extends StatefulWidget {
  const PrivacyPolicyPage({this.deletionRequestApi, super.key});

  final DataDeletionRequestApi? deletionRequestApi;

  @override
  State<PrivacyPolicyPage> createState() => _PrivacyPolicyPageState();
}

class _PrivacyPolicyPageState extends State<PrivacyPolicyPage> {
  DataDeletionRequest? _request;
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadRequest();
  }

  Future<void> _loadRequest() async {
    final api = widget.deletionRequestApi;
    if (api == null) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final request = await api.getRequest();
      if (mounted) setState(() => _request = request);
    } on ApiException catch (exception) {
      if (mounted) setState(() => _error = exception.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Unable to load your request. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _submitRequest() async {
    final api = widget.deletionRequestApi;
    if (api == null || _isSubmitting) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const LocalizedText('Request data deletion'),
        content: const LocalizedText(
          'Your request will be reviewed by FinanceBase. This does not immediately close your account or remove records that must be retained for financial, legal, fraud-prevention or audit purposes.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const LocalizedText('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const LocalizedText('Submit request'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    try {
      final request = await api.submitRequest();
      if (!mounted) return;
      setState(() => _request = request);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.of(context)
                .text('Your request was submitted for review.'),
          ),
        ),
      );
    } on ApiException catch (exception) {
      if (mounted) setState(() => _error = exception.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Unable to submit your request. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(title: const LocalizedText('Privacy and your data')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: LocalizedText(
              'Last updated: December 1, 2026',
              style: TextStyle(fontSize: 12),
            ),
          ),
          const _PolicySection(
            title: 'Information we use',
            body: 'FinanceBase processes information you provide or that is needed to serve your account: identity and contact details, profile and KYC documents, account and loan records, savings and repayment activity, support conversations, notifications, and limited security information such as sign-in history and device or network details.',
          ),
          const _PolicySection(
            title: 'Why we use it',
            body: 'We use this information to verify identity, provide and secure mobile access, administer accounts and financial services, meet regulatory and record-keeping duties, prevent fraud, respond to support requests, and maintain the reliability of the app.',
          ),
          const _PolicySection(
            title: 'Access and safeguards',
            body: 'Information is available to authorized FinanceBase personnel who need it for their work and to service providers used to operate the service. Access controls, secure connections and protected storage are used where supported by the service. Do not send passwords, one-time codes or payment credentials in support messages.',
          ),
          const _PolicySection(
            title: 'Retention',
            body: 'Records are kept only as needed for service, security, dispute handling and applicable financial, legal or regulatory obligations. Financial, identity, fraud-prevention and audit records may need to be retained even when an account is no longer active.',
          ),
          const _PolicySection(
            title: 'Your choices',
            body: 'You can review permitted profile information in the app and contact support about your information. You may submit a data deletion request below. FinanceBase will review what can be deleted or de-identified and what must remain under applicable retention requirements; submitting a request does not guarantee that every record can be erased.',
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Data deletion request',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  const LocalizedText(
                    'Request that FinanceBase review whether eligible personal data can be deleted or de-identified. Financial and other legally required records may be retained.',
                  ),
                  if (widget.deletionRequestApi == null)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: LocalizedText(
                        'Request service is not available right now.',
                      ),
                    )
                  else if (_isLoading)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: AppLoadingState(
                        message: 'Loading your request...',
                      ),
                    )
                  else if (_request != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        '${strings.text('Request status')}: ${_statusLabel(strings, _request!.status)}',
                      ),
                    ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed:
                        widget.deletionRequestApi == null ||
                            _isLoading ||
                            _isSubmitting ||
                            _request?.status == 'pending' ||
                            _request?.status == 'under_review'
                        ? null
                        : _submitRequest,
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.delete_outline),
                    label: const LocalizedText('Request data deletion'),
                  ),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: LocalizedText(
              'This in-app notice describes the customer app data practices. Contact support for questions about a specific record or request.',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(AppStrings strings, String status) {
    final label = switch (status) {
      'pending' => 'Pending review',
      'under_review' => 'Under review',
      'completed' => 'Review completed',
      'retention_required' => 'Some records must be retained',
      'rejected' => 'Request not approved',
      _ => 'Unknown',
    };
    return strings.text(label);
  }
}

class _PolicySection extends StatelessWidget {
  const _PolicySection({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LocalizedText(
            title,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          LocalizedText(body, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
