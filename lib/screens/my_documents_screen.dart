import 'package:flutter/material.dart';

import '../models/tax_document.dart';
import '../services/document_service.dart';
import '../theme/app_theme.dart';
import '../widgets/document_tile.dart';

import 'choose_document_screen.dart';

class MyDocumentsScreen extends StatefulWidget {
  final List<TaxDocument> documents;
  final ValueChanged<TaxDocument> onDocumentAdded;
  final Future<bool> Function(TaxDocument) onDocumentDeleted;
  final VoidCallback onNavigateToDashboard;

  const MyDocumentsScreen({
    super.key,
    required this.documents,
    required this.onDocumentAdded,
    required this.onDocumentDeleted,
    required this.onNavigateToDashboard,
  });

  @override
  State<MyDocumentsScreen> createState() => _MyDocumentsScreenState();
}

class _MyDocumentsScreenState extends State<MyDocumentsScreen> {
  String _selectedFilter = 'All';

  List<TaxDocument> _documents = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  // Load documents from the backend.
  Future<void> _loadDocuments() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final documents = await DocumentService.getDocuments();

      if (!mounted) return;

      setState(() {
        _documents = documents;
        _isLoading = false;
      });

      // Synchronize uploaded documents with HomeScreen.
      for (final doc in documents) {
        widget.onDocumentAdded(doc);
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  // Open document upload screen.
  Future<void> _openChooseFile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ChooseDocumentScreen(
          defaultCategory: 'Income proof',
          defaultTaxYear: '2025/2026',
          returnDestinationTab: 1,
          pickOnlyMode: false,
        ),
      ),
    );

    if (!mounted) return;

    // Refresh the document list after returning from upload.
    await _loadDocuments();
  }

  // Show document details.
  void _showDocumentDetails(TaxDocument doc) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Document Details'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow('File name', doc.fileName),
              const SizedBox(height: 12),
              _detailRow('Category', doc.category),
              const SizedBox(height: 12),
              _detailRow('Tax year', doc.taxYear),
              const SizedBox(height: 12),
              _detailRow('File size', doc.fileSize),
              const SizedBox(height: 12),
              _detailRow(
                'File type',
                doc.fileType == DocFileType.pdf ? 'PDF' : 'Image',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.mutedText,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.darkText,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // Filter documents by file type.
  List<TaxDocument> get _filteredDocuments {
    if (_selectedFilter == 'All') {
      return _documents;
    }

    if (_selectedFilter == 'PDF') {
      return _documents
          .where((doc) => doc.fileType == DocFileType.pdf)
          .toList();
    }

    return _documents.where((doc) => doc.fileType == DocFileType.img).toList();
  }

  // Filter buttons.
  Widget _buildFilterButton(String filter) {
    final selected = _selectedFilter == filter;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedFilter = filter;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF2563EB) : AppColors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? const Color(0xFF2563EB) : AppColors.borderGray,
            ),
          ),
          child: Text(
            filter,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.mutedText,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  // Empty document state.
  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 36,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderGray),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.folder_open_outlined,
            size: 44,
            color: AppColors.mutedText,
          ),
          const SizedBox(height: 12),
          const Text(
            'No documents found',
            style: TextStyle(
              color: AppColors.darkText,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Upload your tax documents to keep them organized.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.mutedText,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _openChooseFile,
            icon: const Icon(Icons.add),
            label: const Text('Upload document'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 13,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              textStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredDocuments = _filteredDocuments;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 18,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TaxMate Logo.
              RichText(
                text: const TextSpan(
                  children: [
                    TextSpan(
                      text: 'Tax',
                      style: TextStyle(
                        color: Color(0xFF1E293B),
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    TextSpan(
                      text: 'Mate',
                      style: TextStyle(
                        color: Color(0xFF2563EB),
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'My Documents',
                style: TextStyle(
                  color: AppColors.darkText,
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 5),

              const Text(
                'Manage all your uploaded tax documents.',
                style: TextStyle(
                  color: AppColors.mutedText,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 24),

              // Total documents card.
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.softBlueBanner,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.folder_copy_outlined,
                      color: AppColors.primaryBlue,
                      size: 30,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Documents',
                            style: TextStyle(
                              color: AppColors.mutedText,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_documents.length}',
                            style: const TextStyle(
                              color: AppColors.primaryBlue,
                              fontSize: 23,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Uploaded Documents',
                    style: TextStyle(
                      color: AppColors.darkText,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${filteredDocuments.length} files',
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              Row(
                children: [
                  _buildFilterButton('All'),
                  const SizedBox(width: 8),
                  _buildFilterButton('PDF'),
                  const SizedBox(width: 8),
                  _buildFilterButton('Images'),
                ],
              ),

              const SizedBox(height: 18),

              // Loading, error, empty, or document list.
              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_errorMessage != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderGray),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 36,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.mutedText,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: _loadDocuments,
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                )
              else if (filteredDocuments.isEmpty)
                _buildEmptyState()
              else
                ...filteredDocuments.map(
                  (doc) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: DocumentTile(
                      doc: doc,
                      onViewDetails: () {
                        _showDocumentDetails(doc);
                      },
                      onDelete: () async {
                        final deleted = await widget.onDocumentDeleted(doc);

                        if (deleted && mounted) {
                          setState(() {
                            _documents.removeWhere(
                              (item) => item.documentId == doc.documentId,
                            );
                          });
                        }
                      },
                    ),
                  ),
                ),

              const SizedBox(height: 18),

              // Main Upload Document Button.
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _openChooseFile,
                  icon: const Icon(Icons.add, size: 20),
                  label: const Text('Upload a document'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
