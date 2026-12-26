
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../models/tax_document.dart';
import '../theme/app_theme.dart';

import 'upload_complete_screen.dart';

class ChooseDocumentScreen extends StatefulWidget {
  final String defaultCategory;
  final String defaultTaxYear;
  final int returnDestinationTab;
  final bool pickOnlyMode;

  const ChooseDocumentScreen({
    super.key,
    this.defaultCategory = 'Employment',
    this.defaultTaxYear = '2025/2026',
    this.returnDestinationTab = 1,
    this.pickOnlyMode = false,
  });

  @override
  State<ChooseDocumentScreen> createState() =>
      _ChooseDocumentScreenState();
}

class _ChooseDocumentScreenState
    extends State<ChooseDocumentScreen> {
  PlatformFile? _selectedFile;
  String _selectedFileSize = '';
  bool _isPicking = false;

  static const int _maxFileSize = 5 * 1024 * 1024;

  late String _selectedCategory;
  late String _selectedTaxYear;

  final List<String> _documentCategories = [
    'Employment',
    'Rental income',
    'Business income',
    'Other',
  ];

  final List<String> _taxYears = [
    '2024/2025',
    '2025/2026',
    '2026/2027',
  ];

  @override
  void initState() {
    super.initState();

    _selectedCategory = widget.defaultCategory;
    _selectedTaxYear = widget.defaultTaxYear;
  }

  Future<void> _pickDocument() async {
    try {
      setState(() {
        _isPicking = true;
      });

      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );

      if (!mounted) return;

      if (file != null) {
        if (file.path == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Could not access the selected file.',
              ),
            ),
          );
          return;
        }

        final bytes = await file.length();

        if (!mounted) return;

        if (bytes == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Could not determine the file size.',
              ),
            ),
          );
          return;
        }

        if (bytes > _maxFileSize) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'File size must not exceed 5 MB. Please select another file.',
              ),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }

        setState(() {
          _selectedFile = file;
          _selectedFileSize = _formatFileSize(bytes);
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('File selection failed: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPicking = false;
        });
      }
    }
  }

  String _formatFileSize(int? bytes) {
    if (bytes == null) return 'Unknown size';

    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }

    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }

  Future<void> _handleContinue() async {
    final file = _selectedFile;

    if (file == null || file.path == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select a document first.',
          ),
        ),
      );
      return;
    }

    final extension = file.extension?.toLowerCase();

    final doc = TaxDocument(
      fileName: file.name,
      category: _selectedCategory,
      taxYear: _selectedTaxYear,
      filePath: file.path,
      fileSize: _selectedFileSize,
      fileType: extension == 'pdf'
          ? DocFileType.pdf
          : DocFileType.img,
    );

    if (widget.pickOnlyMode) {
      Navigator.pop(context, {
        'document': doc,
        'destinationTab': widget.returnDestinationTab,
      });
      return;
    }

    final action = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => UploadCompleteScreen(document: doc),
      ),
    );

    if (!mounted) return;

    Navigator.pop(context, {
      'document': doc,
      'destinationTab': action == 'dashboard'
          ? 0
          : widget.returnDestinationTab,
    });
  }

  InputDecoration _dropdownDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        color: AppColors.mutedText,
        fontSize: 13,
      ),
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.borderGray,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.borderGray,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.primaryBlue,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final file = _selectedFile;
    final isPdf = file?.extension?.toLowerCase() == 'pdf';

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TaxMate logo
              RichText(
                text: const TextSpan(
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                  children: [
                    TextSpan(
                      text: 'Tax',
                      style: TextStyle(
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    TextSpan(
                      text: 'Mate',
                      style: TextStyle(
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'Choose Document',
                style: TextStyle(
                  color: AppColors.darkText,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Select a file to attach to your TaxMate account.',
                style: TextStyle(
                  color: AppColors.mutedText,
                  fontSize: 14.5,
                ),
              ),

              const SizedBox(height: 26),

              const Text(
                'Document Type',
                style: TextStyle(
                  color: AppColors.darkText,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: _dropdownDecoration(
                  'Select document type',
                ),
                items: _documentCategories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedCategory = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 20),

              const Text(
                'Tax Year',
                style: TextStyle(
                  color: AppColors.darkText,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                initialValue: _selectedTaxYear,
                decoration: _dropdownDecoration(
                  'Select tax year',
                ),
                items: _taxYears.map((year) {
                  return DropdownMenuItem<String>(
                    value: year,
                    child: Text(year),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedTaxYear = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 26),

              InkWell(
                onTap: _isPicking ? null : _pickDocument,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 34,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.softBlueBanner.withValues(
                      alpha: 0.45,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.primaryBlue,
                      width: 1.1,
                    ),
                  ),
                  child: Column(
                    children: [
                      if (_isPicking)
                        const CircularProgressIndicator()
                      else
                        const Icon(
                          Icons.description_outlined,
                          color: AppColors.primaryBlue,
                          size: 32,
                        ),

                      const SizedBox(height: 10),

                      Text(
                        _isPicking
                            ? 'Opening files...'
                            : 'Select a file',
                        style: const TextStyle(
                          color: AppColors.primaryBlue,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      const SizedBox(height: 4),

                      const Text(
                        'PDF, JPG or PNG',
                        style: TextStyle(
                          color: AppColors.mutedText,
                          fontSize: 12.5,
                        ),
                      ),

                      const SizedBox(height: 4),

                      const Text(
                        'Maximum file size: 5 MB',
                        style: TextStyle(
                          color: AppColors.mutedText,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Selected file',
                style: TextStyle(
                  color: AppColors.darkText,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.borderGray,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: file == null
                            ? AppColors.borderGray
                            : isPdf
                                ? AppColors.badgeBlueBg
                                : AppColors.badgeGreenBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        file == null
                            ? 'FILE'
                            : isPdf
                                ? 'PDF'
                                : 'IMG',
                        style: TextStyle(
                          color: file == null
                              ? AppColors.mutedText
                              : isPdf
                                  ? AppColors.primaryBlue
                                  : AppColors.badgeGreenText,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            file?.name ?? 'No file selected',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.darkText,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),

                          const SizedBox(height: 3),

                          Text(
                            file == null
                                ? 'Choose a document to continue'
                                : _selectedFileSize,
                            style: const TextStyle(
                              color: AppColors.mutedText,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (file != null)
                      IconButton(
                        tooltip: 'Remove selected file',
                        onPressed: () {
                          setState(() {
                            _selectedFile = null;
                            _selectedFileSize = '';
                          });
                        },
                        icon: const Icon(
                          Icons.close,
                          color: AppColors.mutedText,
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Continue button - web app style
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: file == null || _isPicking
                      ? null
                      : _handleContinue,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        const Color(0xFF2563EB).withValues(alpha: 0.4),
                    disabledForegroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Cancel button - web app secondary style
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF2563EB),
                    backgroundColor: Colors.white,
                    side: const BorderSide(
                      color: Color(0xFF2563EB),
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'Supported file types: PDF, JPG, JPEG and PNG.',
                style: TextStyle(
                  color: AppColors.mutedText,
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
