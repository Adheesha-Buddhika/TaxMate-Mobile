import 'package:flutter/material.dart';

import '../models/tax_document.dart';
import '../models/user_profile.dart';
import '../services/document_service.dart';
import '../theme/app_theme.dart';

import '../widgets/document_tile.dart' as document_widgets;

import 'choose_document_screen.dart';
import 'edit_profile_screen.dart';
import 'my_documents_screen.dart' as documents_screen;
import 'my_profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedNavIndex = 0;

  bool _isLoadingDocuments = false;
  String? _documentsError;

  UserProfile _profile = const UserProfile(
    fullName: 'Kamal Gunasekara',
    nicNumber: '199812345678',
    tin: '',
    email: 'kamal@example.com',
    phone: '+94 77 123 4567',
    address: 'No. 24, Main Street, Colombo',
  );

  final List<TaxDocument> _documents = [];

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  // Load uploaded documents from the backend.
  Future<void> _loadDocuments() async {
    if (!mounted) return;

    setState(() {
      _isLoadingDocuments = true;
      _documentsError = null;
    });

    try {
      final documents = await DocumentService.getDocuments();

      if (!mounted) return;

      setState(() {
        _documents
          ..clear()
          ..addAll(documents);
        _isLoadingDocuments = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _documentsError = e.toString();
        _isLoadingDocuments = false;
      });
    }
  }

  void _addDocument(TaxDocument doc) {
    if (!mounted) return;

    setState(() {
      _documents.removeWhere(
        (item) => item.documentId == doc.documentId,
      );

      _documents.insert(0, doc);
      _documentsError = null;
    });
  }

  // Show confirmation before permanently deleting a document.
  Future<bool> _deleteDocument(TaxDocument doc) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Document?'),
          content: Text(
            'Are you sure you want to permanently delete '
            '"${doc.fileName}"? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return false;

    try {
      final documentId = doc.documentId;

      if (documentId == null || documentId.isEmpty) {
        throw Exception('Document ID is missing.');
      }

      // Delete the actual document from the backend.
      await DocumentService.deleteDocument(documentId);

      if (!mounted) return false;

      setState(() {
        _documents.removeWhere(
          (item) => item.documentId == documentId,
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${doc.fileName} deleted successfully'),
          duration: const Duration(seconds: 3),
        ),
      );

      return true;
    } catch (e) {
      if (!mounted) return false;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not delete document: $e'),
          backgroundColor: Colors.red,
        ),
      );

      return false;
    }
  }

  Future<void> _openChooseDocumentFlow() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => const ChooseDocumentScreen(
          defaultCategory: 'Employment',
          defaultTaxYear: '2025/2026',
          returnDestinationTab: 0,
        ),
      ),
    );

    if (result != null && mounted) {
      final destTab = result['destinationTab'] as int;
      final uploadedDocument = result['document'];

      if (uploadedDocument is TaxDocument) {
        setState(() {
          _documents.removeWhere(
            (item) => item.documentId == uploadedDocument.documentId,
          );

          _documents.insert(0, uploadedDocument);
          _documentsError = null;
          _isLoadingDocuments = false;
        });
      }

      if (destTab >= 0 && destTab < 3) {
        setState(() {
          _selectedNavIndex = destTab;
        });
      }
    }
  }

  Future<void> _openEditProfile() async {
    final updated = await Navigator.push<UserProfile>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(profile: _profile),
      ),
    );

    if (updated != null && mounted) {
      setState(() {
        _profile = updated;
      });
    }
  }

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

  Widget _buildSummarySection() {
    const summaryItems = [
      _SummaryItemData(
        label: 'Total Income',
        value: 'Rs. 850,000.00',
      ),
      _SummaryItemData(
        label: 'Estimated Tax',
        value: 'Rs. 42,500.00',
      ),
      _SummaryItemData(
        label: 'Recorded Expenses',
        value: 'Rs. 320,000.00',
      ),
      _SummaryItemData(
        label: 'Tax Return Status',
        value: 'Submitted',
      ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (int i = 0; i < summaryItems.length; i++) ...[
            _SummaryCard(item: summaryItems[i]),
            if (i < summaryItems.length - 1) const SizedBox(width: 12),
          ],
        ],
      ),
    );
  }

  Widget _buildRecentDocuments() {
    if (_isLoadingDocuments && _documents.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_documentsError != null && _documents.isEmpty) {
      return Container(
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
              Icons.cloud_off_outlined,
              size: 36,
              color: AppColors.mutedText,
            ),
            const SizedBox(height: 10),
            const Text(
              'Unable to load documents',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: _loadDocuments,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    if (_documents.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.borderGray,
          ),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.folder_open_outlined,
              size: 38,
              color: AppColors.mutedText,
            ),
            SizedBox(height: 10),
            Text(
              'No documents yet',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.darkText,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Upload your tax documents to get started.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                color: AppColors.mutedText,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        if (_isLoadingDocuments) const LinearProgressIndicator(),
        ..._documents.take(3).map(
              (doc) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: document_widgets.DocumentTile(
                  doc: doc,
                  onViewDetails: () => _showDocumentDetails(doc),
                  onDelete: () => _deleteDocument(doc),
                ),
              ),
            ),
      ],
    );
  }

  Widget _buildHomeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TaxMate logo matching web application.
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

          const SizedBox(height: 18),

          Text(
            'Hello, ${_profile.firstName} 👋',
            style: const TextStyle(
              color: AppColors.darkText,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),

          const SizedBox(height: 4),

          const Text(
            'Manage your tax documents and personal details.',
            style: TextStyle(
              color: AppColors.mutedText,
              fontSize: 14.5,
            ),
          ),

          const SizedBox(height: 24),

          _buildSummarySection(),

          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent documents',
                style: TextStyle(
                  color: AppColors.darkText,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_documents.length} documents',
                style: const TextStyle(
                  color: AppColors.mutedText,
                  fontSize: 12,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          _buildRecentDocuments(),

          const SizedBox(height: 12),

          // Upload document button matching web application.
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _openChooseDocumentFlow,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomeTab(),
      documents_screen.MyDocumentsScreen(
        documents: _documents,
        onDocumentAdded: _addDocument,
        onDocumentDeleted: _deleteDocument,
        onNavigateToDashboard: () {
          setState(() {
            _selectedNavIndex = 0;
          });
        },
      ),
      MyProfileScreen(
        profile: _profile,
        onEditProfile: _openEditProfile,
        onProfileUpdated: (updated) {
          setState(() {
            _profile = updated;
          });
        },
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: pages[_selectedNavIndex],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedNavIndex,
        onTap: (index) {
          setState(() {
            _selectedNavIndex = index;
          });
        },
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.primaryBlue,
        unselectedItemColor: AppColors.mutedText,
        selectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.description_outlined),
            activeIcon: Icon(Icons.description),
            label: 'Documents',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_circle_outlined),
            activeIcon: Icon(Icons.account_circle),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _SummaryItemData {
  final String label;
  final String value;

  const _SummaryItemData({
    required this.label,
    required this.value,
  });
}

class _SummaryCard extends StatelessWidget {
  final _SummaryItemData item;

  const _SummaryCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 196,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFD6E6FA),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            item.label,
            style: const TextStyle(
              color: AppColors.mutedText,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            item.value,
            style: const TextStyle(
              color: AppColors.darkText,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
