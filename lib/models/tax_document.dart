enum DocFileType { pdf, img }

class TaxDocument {
  final String fileName;
  final String category;
  final String taxYear;
  final String fileSize;
  final DocFileType fileType;
  final String? filePath;

  // Backend document information
  final String? documentId;
  final String? taxPeriodId;

  const TaxDocument({
    required this.fileName,
    required this.category,
    required this.taxYear,
    this.fileSize = '1.2 MB',
    required this.fileType,
    this.filePath,
    this.documentId,
    this.taxPeriodId,
  });
}
