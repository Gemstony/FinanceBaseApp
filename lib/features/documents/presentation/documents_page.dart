import 'package:flutter/material.dart';
import 'package:financebaseapp/core/localization/app_strings.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/api_exception.dart';
import '../../../core/theme/financebase_theme.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_loading_state.dart';
import '../data/customer_document_types.dart';
import '../../../routing/app_routes.dart';
import '../../profile/data/account_media_picker.dart';
import '../../profile/data/customer_account_api.dart';
import '../data/customer_document.dart';

class CustomerDocumentsPage extends StatefulWidget {
  const CustomerDocumentsPage({
    required this.accountApi,
    required this.mediaPicker,
    super.key,
  });

  final CustomerAccountApi accountApi;
  final AccountMediaPicker mediaPicker;

  @override
  State<CustomerDocumentsPage> createState() => _CustomerDocumentsPageState();
}

class _CustomerDocumentsPageState extends State<CustomerDocumentsPage> {
  final _documents = <CustomerDocument>[];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = false;
  int _page = 1;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load(reset: true);
  }

  Future<void> _load({required bool reset}) async {
    if (_isLoadingMore) return;
    setState(() {
      if (reset) {
        _isLoading = true;
        _error = null;
      } else {
        _isLoadingMore = true;
      }
    });
    try {
      final result = await widget.accountApi.getDocuments(
        page: reset ? 1 : _page + 1,
      );
      if (!mounted) return;
      setState(() {
        if (reset) _documents.clear();
        _documents.addAll(result.items);
        _page = result.currentPage;
        _hasMore = result.hasMore;
        _error = null;
      });
    } on ApiException catch (exception) {
      if (mounted) setState(() => _error = exception.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Unable to load your documents. Please try again.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    }
  }

  Future<void> _openUpload() async {
    final uploaded = await context.push<bool>(AppRoutes.documentUpload);
    if (uploaded == true && mounted) {
      await _load(reset: true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: LocalizedText('Document uploaded.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const LocalizedText('KYC documents')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openUpload,
        icon: const Icon(Icons.upload_file_outlined),
        label: const LocalizedText('Upload document'),
      ),
      body: _isLoading && _documents.isEmpty
          ? const AppLoadingState(message: 'Loading your documents...')
          : _error != null && _documents.isEmpty
          ? AppErrorState(
              message: _error!,
              onRetry: () {
                _load(reset: true);
              },
            )
          : RefreshIndicator(
              onRefresh: () => _load(reset: true),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  96,
                ),
                children: [
                  if (_documents.isEmpty)
                    const SizedBox(
                      height: 300,
                      child: AppEmptyState(
                        title: 'No documents yet',
                        message: 'Upload a KYC document when you are ready. Your files are stored privately.',
                        icon: Icons.folder_open_outlined,
                      ),
                    ),
                  for (final document in _documents)
                    _DocumentTile(document: document),
                  if (_error != null && _documents.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: LocalizedText(
                        _error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  if (_hasMore)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.md),
                      child: OutlinedButton(
                        onPressed: _isLoadingMore
                            ? null
                            : () => _load(reset: false),
                        child: _isLoadingMore
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const LocalizedText('Load more'),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class CustomerDocumentUploadPage extends StatefulWidget {
  const CustomerDocumentUploadPage({
    required this.accountApi,
    required this.mediaPicker,
    super.key,
  });

  final CustomerAccountApi accountApi;
  final AccountMediaPicker mediaPicker;

  @override
  State<CustomerDocumentUploadPage> createState() =>
      _CustomerDocumentUploadPageState();
}

class _CustomerDocumentUploadPageState
    extends State<CustomerDocumentUploadPage> {
  final _formKey = GlobalKey<FormState>();
  String? _documentType;
  PickedMedia? _file;
  bool _isUploading = false;
  String? _error;

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _pickFile() async {
    try {
      final picked = await widget.mediaPicker.pickDocument();
      if (picked == null || !mounted) return;
      final validation = validateCustomerDocument(picked);
      if (validation != null) {
        setState(() => _error = validation);
        return;
      }
      setState(() {
        _file = picked;
        _error = null;
      });
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Unable to select that file. Please try again.',
        );
      }
    }
  }

  Future<void> _upload() async {
    if (!_formKey.currentState!.validate()) return;
    final file = _file;
    if (file == null) {
      setState(() => _error = 'Choose a document to upload.');
      return;
    }
    final validation = validateCustomerDocument(file);
    if (validation != null) {
      setState(() => _error = validation);
      return;
    }
    setState(() {
      _isUploading = true;
      _error = null;
    });
    try {
      await widget.accountApi.uploadDocument(
        documentType: _documentType!,
        bytes: file.bytes,
        filename: file.name,
      );
      if (mounted) context.pop(true);
    } on ApiException catch (exception) {
      if (mounted) setState(() => _error = exception.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Unable to upload the document. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const LocalizedText('Upload KYC document')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LocalizedText(
                      'Add a document',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const LocalizedText(
                      'Accepted: PDF, JPG, PNG, DOC, or DOCX. Maximum size: 5 MB.',
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    DropdownButtonFormField<String>(
                      initialValue: _documentType,
                      decoration: InputDecoration(
                        labelText: AppStrings.of(context).text('Document type'),
                      ),
                      items: [
                        for (final type in customerDocumentTypes)
                          DropdownMenuItem(
                            value: type,
                            child: LocalizedText(type),
                          ),
                      ],
                      onChanged: (value) =>
                          setState(() => _documentType = value),
                      validator: (value) => value == null
                          ? AppStrings.of(context)
                                .text('Choose a document type.')
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    OutlinedButton.icon(
                      onPressed: _isUploading ? null : _pickFile,
                      icon: const Icon(Icons.attach_file),
                      label: LocalizedText(
                        _file == null ? 'Choose file' : 'Choose another file',
                      ),
                    ),
                    if (_file != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.description_outlined),
                        title: LocalizedText(_file!.name),
                        subtitle: LocalizedText(
                          _formatBytes(_file!.sizeInBytes),
                        ),
                      ),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      LocalizedText(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    FilledButton.icon(
                      onPressed: _isUploading ? null : _upload,
                      icon: _isUploading
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.cloud_upload_outlined),
                      label: LocalizedText(
                        _isUploading ? 'Uploading...' : 'Upload document',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DocumentTile extends StatelessWidget {
  const _DocumentTile({required this.document});

  final CustomerDocument document;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.description_outlined)),
        title: LocalizedText(document.documentType),
        subtitle: LocalizedText(
          '${document.originalFilename}\n${_formatDate(document.createdAt)}',
        ),
        isThreeLine: true,
        trailing: _StatusChip(status: document.verificationStatus),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final normalized = status.toLowerCase();
    final color = switch (normalized) {
      'verified' => Colors.green,
      'rejected' => Theme.of(context).colorScheme.error,
      _ => Theme.of(context).colorScheme.tertiary,
    };
    final label = status.isEmpty
        ? 'Unknown'
        : '${status[0].toUpperCase()}${status.substring(1)}';
    return Chip(
      label: LocalizedText(label),
      side: BorderSide(color: color.withValues(alpha: 0.35)),
      backgroundColor: color.withValues(alpha: 0.10),
      labelStyle: TextStyle(color: color),
      visualDensity: VisualDensity.compact,
    );
  }
}

String _formatDate(DateTime? date) {
  if (date == null) return 'Date unavailable';
  final local = date.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${local.year}-${two(local.month)}-${two(local.day)}';
}

String _formatBytes(int bytes) {
  if (bytes < 1024 * 1024) return '${(bytes / 1024).ceil()} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}
