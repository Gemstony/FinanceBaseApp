import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:financebaseapp/core/localization/app_strings.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/api_exception.dart';
import '../../../core/config/institution_brand.dart';
import '../../../core/theme/financebase_theme.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_loading_state.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../routing/app_routes.dart';
import '../../documents/data/customer_document.dart';
import '../../documents/data/customer_document_types.dart';
import '../../profile/data/account_media_picker.dart';
import '../../profile/data/customer_account_api.dart';
import '../data/loan_application_api.dart';
import '../data/loan_application_models.dart';

class LoanApplicationsPage extends StatefulWidget {
  const LoanApplicationsPage({required this.applicationApi, super.key});

  final LoanApplicationApi applicationApi;

  @override
  State<LoanApplicationsPage> createState() => _LoanApplicationsPageState();
}

class _LoanApplicationsPageState extends State<LoanApplicationsPage> {
  List<LoanProduct>? _products;
  String? _productError;
  final _applications = <LoanApplication>[];
  bool _loadingProducts = true;
  bool _loadingApplications = true;
  bool _loadingMore = false;
  bool _hasMore = false;
  int _page = 1;
  String? _applicationError;

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _loadApplications(reset: true);
  }

  Future<void> _refresh() async {
    await Future.wait([_loadProducts(), _loadApplications(reset: true)]);
  }

  Future<void> _loadProducts() async {
    setState(() {
      _loadingProducts = true;
      _productError = null;
    });
    try {
      final products = await widget.applicationApi.getProducts();
      if (mounted) setState(() => _products = products);
    } on ApiException catch (exception) {
      if (mounted) setState(() => _productError = exception.message);
    } catch (_) {
      if (mounted) {
        setState(
          () =>
              _productError = 'Unable to load loan products. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _loadingProducts = false);
    }
  }

  Future<void> _loadApplications({required bool reset}) async {
    if (_loadingMore) return;
    setState(() {
      if (reset) {
        _loadingApplications = true;
        _applicationError = null;
      } else {
        _loadingMore = true;
      }
    });
    try {
      final result = await widget.applicationApi.getApplications(
        page: reset ? 1 : _page + 1,
      );
      if (!mounted) return;
      setState(() {
        if (reset) _applications.clear();
        _applications.addAll(result.items);
        _page = result.currentPage;
        _hasMore = result.hasMore;
        _applicationError = null;
      });
    } on ApiException catch (exception) {
      if (mounted) setState(() => _applicationError = exception.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _applicationError =
              'Unable to load your applications. Please try again.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _loadingApplications = false;
          _loadingMore = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const LocalizedText('Loan applications')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            LocalizedText(
              'Your applications',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (_loadingApplications && _applications.isEmpty)
              const LinearProgressIndicator()
            else if (_applicationError != null && _applications.isEmpty)
              AppErrorState(
                message: _applicationError!,
                onRetry: () => _loadApplications(reset: true),
              )
            else if (_applications.isEmpty)
              const AppEmptyState(
                title: 'No applications yet',
                message: 'Applications you submit appear here with their current status.',
                icon: Icons.assignment_outlined,
              )
            else ...[
              for (final application in _applications)
                _ApplicationCard(application: application),
              if (_applicationError != null)
                _InlineError(message: _applicationError!),
              if (_hasMore)
                OutlinedButton(
                  onPressed: _loadingMore
                      ? null
                      : () => _loadApplications(reset: false),
                  child: _loadingMore
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const LocalizedText('Load more applications'),
                ),
            ],
            const SizedBox(height: AppSpacing.xl),
            LocalizedText(
              'Available products',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (_loadingProducts && _products == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_productError != null && _products == null)
              AppErrorState(message: _productError!, onRetry: _loadProducts)
            else if (_products?.isEmpty ?? false)
              const AppEmptyState(
                title: 'No products available',
                message: 'There are no active loan products available right now. Please check again later.',
                icon: Icons.account_balance_outlined,
              )
            else
              for (final product in _products ?? const <LoanProduct>[])
                _ProductCard(
                  product: product,
                  onApply: () => context.push(
                    AppRoutes.loanApplicationNewPath(product.id),
                  ),
                ),
            if (_productError != null && _products != null)
              _InlineError(message: _productError!),
          ],
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, required this.onApply});

  final LoanProduct product;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LocalizedText(
              product.name,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            _DetailLine(
              label: 'Interest rate',
              value: '${product.interestRate.toStringAsFixed(2)}%',
            ),
            _DetailLine(
              label: 'Term range',
              value:
                  '${product.minimumTerm}–${product.maximumTerm} ${_label(product.termUnit)}',
            ),
            _DetailLine(
              label: 'Amount range',
              value:
                  '${_money(product.minimumAmount)}–${_money(product.maximumAmount)}',
            ),
            const SizedBox(height: AppSpacing.sm),
            FilledButton.icon(
              onPressed: onApply,
              icon: const Icon(Icons.arrow_forward),
              label: const LocalizedText('View and apply'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({required this.application});

  final LoanApplication application;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        title: LocalizedText(application.applicationNumber),
        subtitle: LocalizedText(
          '${application.productName} · ${_date(application.createdAt ?? application.applicationDate)}',
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            LocalizedText(_label(application.status)),
            const Icon(Icons.chevron_right, size: 18),
          ],
        ),
        onTap: () =>
            context.push(AppRoutes.loanApplicationDetailPath(application.id)),
      ),
    );
  }
}

class LoanApplicationWizardPage extends StatefulWidget {
  const LoanApplicationWizardPage({
    required this.applicationApi,
    required this.accountApi,
    required this.mediaPicker,
    required this.productId,
    super.key,
  });

  final LoanApplicationApi applicationApi;
  final CustomerAccountApi accountApi;
  final AccountMediaPicker mediaPicker;
  final int productId;

  @override
  State<LoanApplicationWizardPage> createState() =>
      _LoanApplicationWizardPageState();
}

class _LoanApplicationWizardPageState extends State<LoanApplicationWizardPage> {
  final _amountController = TextEditingController();
  final _purposeController = TextEditingController();
  final _termController = TextEditingController();
  final _incomeController = TextEditingController();
  final _expensesController = TextEditingController();
  String? _documentType;
  final _formKey = GlobalKey<FormState>();
  final _uploadedDocuments = <CustomerDocument>[];
  LoanProduct? _product;
  PickedMedia? _pickedDocument;
  bool _loadingProduct = true;
  bool _uploadingDocument = false;
  bool _submitting = false;
  bool _submissionUncertain = false;
  double? _uploadProgress;
  String? _error;
  String? _submissionKey;
  String? _submissionFingerprint;
  LoanApplication? _submittedApplication;
  int _step = 0;

  @override
  void initState() {
    super.initState();
    _loadProduct();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _purposeController.dispose();
    _termController.dispose();
    _incomeController.dispose();
    _expensesController.dispose();
    super.dispose();
  }

  Future<void> _loadProduct() async {
    try {
      final products = await widget.applicationApi.getProducts();
      final matches = products.where(
        (product) => product.id == widget.productId,
      );
      if (mounted) {
        setState(() {
          _product = matches.isEmpty ? null : matches.first;
          if (_product == null) {
            _error = 'This loan product is no longer available.';
          }
          _loadingProduct = false;
        });
      }
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() {
          _error = exception.message;
          _loadingProduct = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Unable to load this loan product. Please try again.';
          _loadingProduct = false;
        });
      }
    }
  }

  double? _validAmount() {
    final value = double.tryParse(_amountController.text.trim());
    final product = _product;
    if (value == null ||
        !value.isFinite ||
        product == null ||
        value < product.minimumAmount ||
        value > product.maximumAmount) {
      return null;
    }
    return value;
  }

  int? _validTerm() {
    final value = int.tryParse(_termController.text.trim());
    final product = _product;
    if (value == null ||
        product == null ||
        value < product.minimumTerm ||
        value > product.maximumTerm) {
      return null;
    }
    return value;
  }

  Future<void> _pickDocument() async {
    try {
      final file = await widget.mediaPicker.pickDocument();
      if (file == null || !mounted) return;
      final validation = validateCustomerDocument(file);
      setState(() {
        _pickedDocument = validation == null ? file : null;
        _error = validation;
      });
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Unable to select that file. Please try again.',
        );
      }
    }
  }

  Future<void> _uploadDocument() async {
    final file = _pickedDocument;
    final documentType = _documentType;
    if (file == null) {
      setState(() => _error = 'Choose a document to upload.');
      return;
    }
    if (documentType == null) {
      setState(() => _error = 'Choose a document type.');
      return;
    }
    final validation = validateCustomerDocument(file);
    if (validation != null) {
      setState(() => _error = validation);
      return;
    }

    setState(() {
      _uploadingDocument = true;
      _uploadProgress = 0;
      _error = null;
    });
    try {
      final document = await widget.accountApi.uploadDocument(
        documentType: documentType,
        bytes: file.bytes,
        filename: file.name,
        onSendProgress: (sent, total) {
          if (!mounted || total <= 0) return;
          setState(() => _uploadProgress = (sent / total).clamp(0.0, 1.0));
        },
      );
      if (mounted) {
        setState(() {
          _uploadedDocuments.add(document);
          _pickedDocument = null;
          _uploadProgress = 1;
        });
      }
    } on ApiException catch (exception) {
      if (mounted) setState(() => _error = exception.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Unable to upload the document. Please try again.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _uploadingDocument = false;
          _uploadProgress = null;
        });
      }
    }
  }

  void _continue() {
    if (_submissionUncertain || _submittedApplication != null) return;
    if (_step == 0 && !_formKey.currentState!.validate()) return;
    if (_step == 1 && !_formKey.currentState!.validate()) return;
    if (_step < 3) {
      setState(() {
        _step++;
        _error = null;
      });
    }
  }

  void _goToStep(int step) {
    if (_submissionUncertain || _submittedApplication != null) return;
    setState(() {
      _step = step;
      _error = null;
    });
  }

  Map<String, dynamic> _submissionFields() => {
    'loan_product_id': widget.productId,
    'requested_amount': _validAmount(),
    'requested_term': _validTerm(),
    'purpose': _purposeController.text.trim().isEmpty
        ? null
        : _purposeController.text.trim(),
    'declared_monthly_income': double.tryParse(_incomeController.text.trim()),
    'declared_monthly_expenses': double.tryParse(
      _expensesController.text.trim(),
    ),
  };

  Future<void> _submit() async {
    if (_submittedApplication != null || _submitting) return;
    final fields = _submissionFields();
    final fingerprint = jsonEncode(fields);
    if (fingerprint != _submissionFingerprint) {
      _submissionFingerprint = fingerprint;
      _submissionKey = CustomerLoanApplicationApiService.createIdempotencyKey();
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final application = await widget.applicationApi.submitApplication(
        fields: fields,
        idempotencyKey: _submissionKey!,
      );
      if (mounted) setState(() => _submittedApplication = application);
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() {
          _error = _validationMessage(exception);
          _submissionUncertain = exception.type != ApiErrorType.validation;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'We could not confirm the submission. Retry the same request to avoid creating a duplicate.';
          _submissionUncertain = true;
        });
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  String _validationMessage(ApiException exception) {
    if (exception.validationErrors.isEmpty) return exception.message;
    return [
      exception.message,
      for (final entry in exception.validationErrors.entries)
        '${_label(entry.key)}: ${entry.value.join(' ')}',
    ].join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final product = _product;
    final submitted = _submittedApplication;
    return Scaffold(
      appBar: AppBar(title: const LocalizedText('Loan application')),
      body: _loadingProduct
          ? const AppLoadingState(message: 'Loading loan product...')
          : product == null
          ? AppErrorState(
              message: _error ?? 'This loan product is unavailable.',
              onRetry: _loadProduct,
            )
          : submitted != null
          ? _SubmissionConfirmation(application: submitted)
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  LocalizedText(
                    product.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _StepIndicator(step: _step),
                  const SizedBox(height: AppSpacing.md),
                  if (_step == 0) _buildRequestStep(product),
                  if (_step == 1) _buildDeclarationStep(),
                  if (_step == 2) _buildDocumentsStep(),
                  if (_step == 3) _buildReviewStep(),
                  if (_error != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    _InlineError(message: _error!),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  if (_step < 3) ...[
                    if (_step > 0)
                      OutlinedButton(
                        onPressed: _submissionUncertain
                            ? null
                            : () => setState(() => _step--),
                        child: const LocalizedText('Back'),
                      ),
                    const SizedBox(height: AppSpacing.sm),
                    FilledButton(
                      onPressed: _uploadingDocument ? null : _continue,
                      child: LocalizedText(
                        _step == 2 ? 'Review application' : 'Continue',
                      ),
                    ),
                  ] else ...[
                    if (_submissionUncertain)
                      const Padding(
                        padding: EdgeInsets.only(bottom: AppSpacing.md),
                        child: LocalizedText(
                          'Editing is paused because the server may have received this application. Retry with the same request or check your application list.',
                        ),
                      ),
                    FilledButton(
                      onPressed: _submitting ? null : _submit,
                      child: _submitting
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : LocalizedText(
                              _submissionUncertain
                                  ? 'Retry submission'
                                  : 'Submit application',
                            ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildRequestStep(LoanProduct product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LocalizedText(
          '1. Loan request',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: _amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: AppStrings.of(context).text('Requested amount'),
            helperText:
                'Allowed range: ${_money(product.minimumAmount)}–${_money(product.maximumAmount)}',
          ),
          validator: (value) {
            final amount = double.tryParse(value?.trim() ?? '');
            if (amount == null || !amount.isFinite || amount <= 0) {
              return AppStrings.of(context).text('Enter a valid amount.');
            }
            if (amount < product.minimumAmount ||
                amount > product.maximumAmount) {
              return AppStrings.of(context)
                  .text('Enter an amount within this product range.');
            }
            return null;
          },
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: _termController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText:
                '${AppStrings.of(context).text('Term')} (${_label(product.termUnit)})',
            helperText:
                'Allowed range: ${product.minimumTerm}–${product.maximumTerm}',
          ),
          validator: (value) {
            final term = int.tryParse(value?.trim() ?? '');
            if (term == null || term < 1) {
              return AppStrings.of(context).text('Enter a valid term.');
            }
            if (term < product.minimumTerm || term > product.maximumTerm) {
              return AppStrings.of(context)
                  .text('Enter a term within this product range.');
            }
            return null;
          },
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: _purposeController,
          maxLength: 1000,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: AppStrings.of(context).text('Purpose (optional)'),
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }

  Widget _buildDeclarationStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LocalizedText(
          '2. Monthly declarations',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        const LocalizedText(
          'Enter your monthly income and expenses. Your institution validates these figures when you submit.',
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: _incomeController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: AppStrings.of(context).text('Monthly income'),
          ),
          validator: (value) =>
              _validateNonNegative(value, 'income', AppStrings.of(context)),
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: _expensesController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: AppStrings.of(context).text('Monthly expenses'),
          ),
          validator: (value) =>
              _validateNonNegative(value, 'expenses', AppStrings.of(context)),
        ),
      ],
    );
  }

  Widget _buildDocumentsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LocalizedText(
          '3. Documents',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        const Card(
          child: ListTile(
            leading: Icon(Icons.info_outline),
            title: LocalizedText(
              'No application-specific document requirements are configured.',
            ),
            subtitle: LocalizedText(
              'Uploads here are saved to your KYC documents and are not linked to this loan application.',
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        DropdownButtonFormField<String>(
          initialValue: _documentType,
          decoration: InputDecoration(
            labelText: AppStrings.of(context).text('Document type'),
          ),
          items: [
            for (final type in customerDocumentTypes)
              DropdownMenuItem(value: type, child: LocalizedText(type)),
          ],
          onChanged: (value) => setState(() => _documentType = value),
          validator: (value) => value == null
              ? AppStrings.of(context).text('Choose a document type.')
              : null,
        ),
        const SizedBox(height: AppSpacing.sm),
        const LocalizedText(
          'Upload an official identity, education or government document.',
        ),
        OutlinedButton.icon(
          onPressed: _uploadingDocument ? null : _pickDocument,
          icon: const Icon(Icons.attach_file),
          label: LocalizedText(
            _pickedDocument == null
                ? 'Choose a KYC document'
                : _pickedDocument!.name,
          ),
        ),
        if (_pickedDocument != null)
          LocalizedText(
            '${(_pickedDocument!.sizeInBytes / 1024).ceil()} KB · PDF, JPG, PNG, DOC or DOCX · 5 MB max',
          ),
        if (_uploadingDocument) ...[
          const SizedBox(height: AppSpacing.sm),
          LinearProgressIndicator(value: _uploadProgress),
          const SizedBox(height: AppSpacing.xs),
          LocalizedText(
            _uploadProgress == null
                ? 'Uploading document...'
                : 'Uploading ${(_uploadProgress! * 100).round()}%',
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: _uploadingDocument ? null : _uploadDocument,
          icon: const Icon(Icons.cloud_upload_outlined),
          label: const LocalizedText('Upload to KYC documents'),
        ),
        for (final document in _uploadedDocuments)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.check_circle_outline),
            title: LocalizedText(document.originalFilename),
            subtitle: LocalizedText(
              '${document.documentType} · ${_label(document.verificationStatus)}',
            ),
          ),
      ],
    );
  }

  Widget _buildReviewStep() {
    final product = _product!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LocalizedText(
          '4. Review',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        _ReviewCard(
          title: 'Loan request',
          onEdit: _submissionUncertain ? null : () => _goToStep(0),
          rows: [
            _ReviewRow('Product', product.name),
            _ReviewRow('Amount', _money(_validAmount() ?? 0)),
            _ReviewRow(
              'Term',
              '${_validTerm() ?? 0} ${_label(product.termUnit)}',
            ),
            _ReviewRow(
              'Purpose',
              _purposeController.text.trim().isEmpty
                  ? 'Not provided'
                  : _purposeController.text.trim(),
            ),
          ],
        ),
        _ReviewCard(
          title: 'Monthly declarations',
          onEdit: _submissionUncertain ? null : () => _goToStep(1),
          rows: [
            _ReviewRow(
              'Income',
              _money(double.tryParse(_incomeController.text) ?? 0),
            ),
            _ReviewRow(
              'Expenses',
              _money(double.tryParse(_expensesController.text) ?? 0),
            ),
          ],
        ),
        _ReviewCard(
          title: 'Documents',
          onEdit: _submissionUncertain ? null : () => _goToStep(2),
          rows: [
            _ReviewRow(
              'KYC uploads',
              _uploadedDocuments.isEmpty
                  ? 'None'
                  : _uploadedDocuments
                        .map((document) => document.originalFilename)
                        .join(', '),
            ),
          ],
        ),
        const Card(
          child: ListTile(
            leading: Icon(Icons.info_outline),
            title: LocalizedText('Submitting is not approval.'),
            subtitle: LocalizedText(
              'Your application is sent to ${InstitutionBrand.name} for staff review. Submission is not approval.',
            ),
          ),
        ),
      ],
    );
  }
}

class LoanApplicationDetailPage extends StatefulWidget {
  const LoanApplicationDetailPage({
    required this.applicationApi,
    required this.applicationId,
    super.key,
  });

  final LoanApplicationApi applicationApi;
  final int applicationId;

  @override
  State<LoanApplicationDetailPage> createState() =>
      _LoanApplicationDetailPageState();
}

class _LoanApplicationDetailPageState extends State<LoanApplicationDetailPage> {
  LoanApplication? _application;
  String? _error;
  bool _loading = true;
  bool _requestInProgress = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_requestInProgress) return;
    _requestInProgress = true;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final application = await widget.applicationApi.getApplication(
        widget.applicationId,
      );
      if (mounted) setState(() => _application = application);
    } on ApiException catch (exception) {
      if (mounted) setState(() => _error = exception.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Unable to load this application. Please try again.',
        );
      }
    } finally {
      _requestInProgress = false;
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _cancel() async {
    final application = _application;
    if (application == null || application.status != 'draft') return;
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Cancel draft application?',
      message:
          'This will mark ${application.applicationNumber} as cancelled. This action cannot be undone.',
      confirmLabel: 'Cancel application',
      isDestructive: true,
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await widget.applicationApi.cancelApplication(application.id);
      await _load();
    } on ApiException catch (exception) {
      if (mounted) setState(() => _error = exception.message);
      if (mounted) setState(() => _loading = false);
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Unable to cancel this draft. Please try again.';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final application = _application;
    return Scaffold(
      appBar: AppBar(title: const LocalizedText('Application details')),
      body: _loading && application == null
          ? const AppLoadingState(message: 'Loading application...')
          : application == null
          ? AppErrorState(
              message: _error ?? 'This application is unavailable.',
              onRetry: _load,
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  if (_error != null) _InlineError(message: _error!),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LocalizedText(
                            application.applicationNumber,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          LocalizedText(application.productName),
                          const SizedBox(height: AppSpacing.md),
                          LocalizedText(
                            'Current application status',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          LocalizedText(
                            _label(application.status),
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                  _ReviewCard(
                    title: 'Application',
                    rows: [
                      _ReviewRow('Amount', _money(application.requestedAmount)),
                      _ReviewRow(
                        'Term',
                        '${application.requestedTerm} ${_label(application.termUnit)}',
                      ),
                      _ReviewRow(
                        'Purpose',
                        application.purpose.isEmpty
                            ? 'Not provided'
                            : application.purpose,
                      ),
                      _ReviewRow(
                        'Monthly income',
                        _money(application.declaredMonthlyIncome),
                      ),
                      _ReviewRow(
                        'Monthly expenses',
                        _money(application.declaredMonthlyExpenses),
                      ),
                      _ReviewRow(
                        'Submitted',
                        _date(
                          application.createdAt ?? application.applicationDate,
                        ),
                      ),
                    ],
                  ),
                  if (application.rejectedReason != null)
                    _ReviewCard(
                      title: 'Decision note',
                      rows: [_ReviewRow('Reason', application.rejectedReason!)],
                    ),
                  if (application.status == 'draft')
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.md),
                      child: OutlinedButton.icon(
                        onPressed: _loading ? null : _cancel,
                        icon: const Icon(Icons.cancel_outlined),
                        label: const LocalizedText('Cancel draft'),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _SubmissionConfirmation extends StatelessWidget {
  const _SubmissionConfirmation({required this.application});

  final LoanApplication application;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_outline, size: 56),
            const SizedBox(height: AppSpacing.md),
            LocalizedText(
              'Application received',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            LocalizedText(
              '${application.applicationNumber} was received by ${InstitutionBrand.name}. Current status: ${_label(application.status)}. Submission is not approval.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: () => context.go(
                AppRoutes.loanApplicationDetailPath(application.id),
              ),
              child: const LocalizedText('View application status'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.step});

  final int step;

  static const labels = ['Request', 'Declarations', 'Documents', 'Review'];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(value: (step + 1) / labels.length),
        const SizedBox(height: AppSpacing.xs),
        LocalizedText('Step ${step + 1} of ${labels.length}: ${labels[step]}'),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.title, required this.rows, this.onEdit});

  final String title;
  final List<_ReviewRow> rows;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: LocalizedText(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (onEdit != null)
                  TextButton(
                    onPressed: onEdit,
                    child: const LocalizedText('Edit'),
                  ),
              ],
            ),
            for (final row in rows)
              _DetailLine(label: row.label, value: row.value),
          ],
        ),
      ),
    );
  }
}

class _ReviewRow {
  const _ReviewRow(this.label, this.value);

  final String label;
  final String value;
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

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
              style: TextStyle(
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

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Card(
    color: Theme.of(context).colorScheme.errorContainer,
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: LocalizedText(
        message,
        style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer),
      ),
    ),
  );
}

String? _validateNonNegative(String? value, String label, AppStrings strings) {
  final amount = double.tryParse(value?.trim() ?? '');
  if (amount == null || !amount.isFinite || amount < 0) {
    return strings.text(
      label == 'income'
          ? 'Enter valid monthly income (zero or more).'
          : 'Enter valid monthly expenses (zero or more).',
    );
  }
  if (amount > 9999999999999.99) {
    return strings.text(
      label == 'income'
          ? 'Monthly income is above the allowed limit.'
          : 'Monthly expenses are above the allowed limit.',
    );
  }
  return null;
}

String _money(double value) => value.toStringAsFixed(2);

String _date(DateTime? date) {
  if (date == null) return 'Not available';
  return '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

String _label(String value) {
  if (value.isEmpty) return 'Not available';
  return value
      .split(RegExp(r'[_\s]+'))
      .where((part) => part.isNotEmpty)
      .map(
        (part) => '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}',
      )
      .join(' ');
}
