import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../models/tax_document.dart';
import '../services/document_service.dart';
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
  State<ChooseDocumentScreen> createState() => _ChooseDocumentScreenState();
}

class _ChooseDocumentScreenState extends State<ChooseDocumentScreen> {
  PlatformFile? _selectedFile;
  String _selectedFileSize = '';

  bool _isPicking = false;
  bool _isUploading = false;
  bool _isLoadingTaxPeriods = false;

  static const int _maxFileSize = 5 * 1024 * 1024;

  late String _selectedCategory;
  late String _selectedTaxYear;

  String? _taxPeriodError;

  List<Map<String, dynamic>> _taxPeriods = [];

  final List<String> _documentCategories = [
    'Income proof',
    'Deduction proof',
    'Financial record',
    'Identity document',
    'Other',
  ];

  final List<String> _fallbackTaxYears = [
    '2024/2025',
    '2025/2026',
    '2026/2027',
  ];

  List<String> get _availableTaxYears {
    if (_taxPeriods.isNotEmpty) {
      return _taxPeriods
          .map((period) => period['period_name'].toString())
          .toList();
    }

    if (widget.pickOnlyMode) {
      return _fallbackTaxYears;
    }

    return [];
  }

  @override
  void initState() {
    super.initState();

    _selectedCategory = _mapDefaultCategory(widget.defaultCategory);
    _selectedTaxYear = widget.defaultTaxYear;

    _loadTaxPeriods();
  }

  String _mapDefaultCategory(String category) {
    if (_documentCategories.contains(category)) {
      return category;
    }

    if (category == 'Other') {
      return 'Other';
    }

    return 'Income proof';
  }

  Future<void> _loadTaxPeriods() async {
    if (widget.pickOnlyMode) {
      return;
    }

    setState(() {
      _isLoadingTaxPeriods = true;
      _taxPeriodError = null;
    });

    try {
      final periods = await DocumentService.getTaxPeriods();

      if (!mounted) return;

      setState(() {
        _taxPeriods = periods;

        if (periods.isNotEmpty) {
          final availableYears = periods
              .map((period) => period['period_name'].toString())
              .toList();

          if (!availableYears.contains(_selectedTaxYear)) {
            _selectedTaxYear = availableYears.first;
          }
        } else {
          _taxPeriodError = 'No active tax periods are available.';
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _taxPeriodError = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingTaxPeriods = false;
        });
      }
    }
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
        final bytes = await file.length();

        if (!mounted) return;

        if (bytes == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not determine the file size.'),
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

    if (file == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a document first.'),
        ),
      );
      return;
    }

    final extension = file.extension?.toLowerCase();

    final fileType = extension == 'pdf' ? DocFileType.pdf : DocFileType.img;

    // My Documents selection mode:
    // Return the selected document without uploading it.
    if (widget.pickOnlyMode) {
      final doc = TaxDocument(
        fileName: file.name,
        category: _selectedCategory,
        taxYear: _selectedTaxYear,
        filePath: file.path,
        fileSize: _selectedFileSize,
        fileType: fileType,
      );

      Navigator.pop(context, {
        'document': doc,
        'destinationTab': widget.returnDestinationTab,
      });

      return;
    }

    // Find the backend tax period ID for the selected year.
    final selectedPeriod = _taxPeriods.firstWhere(
      (period) => period['period_name'].toString() == _selectedTaxYear,
      orElse: () => <String, dynamic>{},
    );

    final taxPeriodId = selectedPeriod['tax_period_id']?.toString();

    if (taxPeriodId == null || taxPeriodId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'A valid tax period is not available. Please try again.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      // Read file bytes. This also works when file.path is null in Chrome.
      final fileBytes = await file.readAsBytes();

      if (!mounted) return;

      // Upload the document to the backend.
      final uploadedDocument = await DocumentService.uploadDocument(
        fileBytes: fileBytes,
        fileName: file.name,
        category: _selectedCategory,
        taxPeriodId: taxPeriodId,
        taxYear: _selectedTaxYear,
        fileSize: _selectedFileSize,
        fileType: fileType,
      );

      if (!mounted) return;

      // Show the success screen only after a successful backend response.
      final action = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (_) => UploadCompleteScreen(
            document: uploadedDocument,
          ),
        ),
      );

      if (!mounted) return;

      Navigator.pop(context, {
        'document': uploadedDocument,
        'destinationTab':
            action == 'dashboard' ? 0 : widget.returnDestinationTab,
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Upload failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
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
    final availableYears = _availableTaxYears;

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
                key: ValueKey(_selectedCategory),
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
                key: ValueKey(_selectedTaxYear),
                initialValue: availableYears.contains(_selectedTaxYear)
                    ? _selectedTaxYear
                    : null,
                decoration: _dropdownDecoration(
                  'Select tax year',
                ),
                items: availableYears.map((year) {
                  return DropdownMenuItem<String>(
                    value: year,
                    child: Text(year),
                  );
                }).toList(),
                onChanged: availableYears.isEmpty
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() {
                            _selectedTaxYear = value;
                          });
                        }
                      },
              ),

              if (_isLoadingTaxPeriods) ...[
                const SizedBox(height: 8),
                const Row(
                  children: [
                    SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Loading tax years...',
                      style: TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],

              if (_taxPeriodError != null && !widget.pickOnlyMode) ...[
                const SizedBox(height: 8),
                Text(
                  _taxPeriodError!,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                  ),
                ),
                TextButton(
                  onPressed: _isLoadingTaxPeriods ? null : _loadTaxPeriods,
                  child: const Text('Retry'),
                ),
              ],

              const SizedBox(height: 26),

              InkWell(
                onTap: _isPicking || _isUploading ? null : _pickDocument,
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
                        _isPicking ? 'Opening files...' : 'Select a file',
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
                        onPressed: _isUploading
                            ? null
                            : () {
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

              // Continue button
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: file == null ||
                          _isPicking ||
                          _isUploading ||
                          (!widget.pickOnlyMode &&
                              (availableYears.isEmpty || _isLoadingTaxPeriods))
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
                  child: _isUploading
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Uploading...',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        )
                      : const Text(
                          'Continue',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 12),

              // Cancel button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _isUploading ? null : () => Navigator.pop(context),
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
