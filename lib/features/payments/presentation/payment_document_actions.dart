import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:financebaseapp/core/localization/app_strings.dart';
import 'package:pdfx/pdfx.dart';

import '../../../core/errors/api_exception.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_loading_state.dart';

class PaymentDocumentAction extends StatefulWidget {
  const PaymentDocumentAction({
    required this.title,
    required this.label,
    required this.loadDocument,
    super.key,
  });

  final String title;
  final String label;
  final Future<Uint8List> Function() loadDocument;

  @override
  State<PaymentDocumentAction> createState() => _PaymentDocumentActionState();
}

class _PaymentDocumentActionState extends State<PaymentDocumentAction> {
  bool _isLoading = false;

  Future<void> _open() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      final bytes = await widget.loadDocument();
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) =>
              PaymentPdfViewerPage(title: widget.title, bytes: bytes),
        ),
      );
    } on ApiException catch (exception) {
      if (mounted) _showError(exception.message);
    } catch (_) {
      if (mounted) {
        _showError('Unable to open this document. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: LocalizedText(message)));
  }

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: _isLoading ? null : _open,
    icon: _isLoading
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(Icons.picture_as_pdf_outlined),
    label: LocalizedText(_isLoading ? 'Loading PDF...' : widget.label),
  );
}

class PaymentPdfViewerPage extends StatefulWidget {
  const PaymentPdfViewerPage({
    required this.title,
    required this.bytes,
    super.key,
  });

  final String title;
  final Uint8List bytes;

  @override
  State<PaymentPdfViewerPage> createState() => _PaymentPdfViewerPageState();
}

class _PaymentPdfViewerPageState extends State<PaymentPdfViewerPage> {
  late final PdfController _controller;
  PdfDocument? _document;
  String? _error;

  @override
  void initState() {
    super.initState();
    final documentFuture = PdfDocument.openData(widget.bytes);
    _controller = PdfController(document: documentFuture);
    documentFuture.then(
      (document) {
        if (mounted) {
          _document = document;
        } else {
          document.close();
        }
      },
      onError: (Object error) {
        if (mounted) setState(() => _error = error.toString());
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _document?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: LocalizedText(widget.title)),
    body: _error != null
        ? AppErrorState(
            title: 'Document unavailable',
            message: 'This PDF could not be displayed. Please try again.',
          )
        : PdfView(
            controller: _controller,
            builders: PdfViewBuilders<DefaultBuilderOptions>(
              options: const DefaultBuilderOptions(),
              documentLoaderBuilder: (_) =>
                  const AppLoadingState(message: 'Opening secure document...'),
              errorBuilder: (_, error) => const AppErrorState(
                title: 'Document unavailable',
                message: 'This PDF could not be displayed. Please try again.',
              ),
            ),
          ),
  );
}
