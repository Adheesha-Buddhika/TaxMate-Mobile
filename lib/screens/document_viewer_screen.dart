import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

import '../models/tax_document.dart';
import '../services/document_service.dart';
import '../theme/app_theme.dart';

class DocumentViewerScreen extends StatefulWidget {
  final TaxDocument document;

  const DocumentViewerScreen({
    super.key,
    required this.document,
  });

  @override
  State<DocumentViewerScreen> createState() => _DocumentViewerScreenState();
}

class _DocumentViewerScreenState extends State<DocumentViewerScreen> {
  late Future<Uint8List> _documentFuture;

  @override
  void initState() {
    super.initState();
    _loadDocument();
  }

  void _loadDocument() {
    final documentId = widget.document.documentId;

    if (documentId == null || documentId.isEmpty) {
      _documentFuture = Future.error(
        'Document ID is missing.',
      );
      return;
    }

    _documentFuture = DocumentService.downloadDocument(documentId);
  }

  @override
  Widget build(BuildContext context) {
    final isPdf = widget.document.fileType == DocFileType.pdf;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: Text(
          widget.document.fileName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.darkText,
        elevation: 0,
      ),
      body: FutureBuilder<Uint8List>(
        future: _documentFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Unable to display document',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error?.toString() ?? 'Please try again.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton(
                      onPressed: () {
                        setState(_loadDocument);
                      },
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final bytes = snapshot.data!;

          if (isPdf) {
            return PdfViewer.data(
              Uint8List.fromList(bytes),
              sourceName: widget.document.fileName,
            );
          }

          return Center(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 5,
              child: Image.memory(
                bytes,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Text(
                    'Unable to display this image.',
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
