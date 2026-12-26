
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';

import '../models/tax_document.dart';
import '../theme/app_theme.dart';

class DocumentTile extends StatelessWidget {
  final TaxDocument doc;
  final VoidCallback? onViewDetails;
  final VoidCallback? onDelete;

  const DocumentTile({
    super.key,
    required this.doc,
    this.onViewDetails,
    this.onDelete,
  });

  // Open the selected document
  Future<void> _viewDocument(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final path = doc.filePath;

    if (path == null || path.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('No file attached to this document'),
        ),
      );
      return;
    }

    final result = await OpenFilex.open(path);

    if (result.type != ResultType.done) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Could not open file: ${result.message}',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPdf = doc.fileType == DocFileType.pdf;

    return Container(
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
          // Document type icon
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isPdf
                  ? AppColors.badgeBlueBg
                  : AppColors.badgeGreenBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              isPdf ? 'PDF' : 'IMG',
              style: TextStyle(
                color: isPdf
                    ? AppColors.primaryBlue
                    : AppColors.badgeGreenText,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Document information
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doc.fileName,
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
                  '${doc.category} • ${doc.taxYear}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  doc.fileSize,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),

          // Three-dot popup menu
          PopupMenuButton<String>(
            tooltip: 'Document actions',
            icon: const Icon(
              Icons.more_vert,
              color: AppColors.mutedText,
            ),
            onSelected: (value) {
              switch (value) {
                case 'view':
                  _viewDocument(context);
                  break;

                case 'details':
                  onViewDetails?.call();
                  break;

                case 'delete':
                  onDelete?.call();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: 'view',
                child: Row(
                  children: [
                    Icon(
                      Icons.visibility_outlined,
                      size: 20,
                      color: AppColors.primaryBlue,
                    ),
                    SizedBox(width: 12),
                    Text('View'),
                  ],
                ),
              ),

              const PopupMenuItem<String>(
                value: 'details',
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 20,
                      color: AppColors.primaryBlue,
                    ),
                    SizedBox(width: 12),
                    Text('View details'),
                  ],
                ),
              ),

              const PopupMenuDivider(),

              const PopupMenuItem<String>(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline,
                      size: 20,
                      color: Colors.red,
                    ),
                    SizedBox(width: 12),
                    Text(
                      'Delete document',
                      style: TextStyle(
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
