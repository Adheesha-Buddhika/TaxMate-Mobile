import 'dart:convert';
import 'package:http_parser/http_parser.dart';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../models/tax_document.dart';
import 'auth_service.dart';

class DocumentServiceException implements Exception {
  final String message;

  const DocumentServiceException(this.message);

  @override
  String toString() => message;
}

class DocumentService {
  static const String _baseUrl = 'http://localhost:5000';

  static Map<String, String> get _headers {
    final token = AuthService.accessToken;

    if (token == null || token.isEmpty) {
      throw const DocumentServiceException(
        'Your session has expired. Please log in again.',
      );
    }

    return {
      'Authorization': 'Bearer $token',
    };
  }

  // Get active tax periods from the backend.
  static Future<List<Map<String, dynamic>>> getTaxPeriods() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/tax-periods'),
        headers: _headers,
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode != 200) {
        throw DocumentServiceException(
          responseData['message']?.toString() ?? 'Unable to load tax periods.',
        );
      }

      final List<dynamic> periods = responseData['data'] ?? [];

      return periods
          .map((period) => Map<String, dynamic>.from(period))
          .toList();
    } on DocumentServiceException {
      rethrow;
    } catch (e) {
      throw const DocumentServiceException(
        'Unable to connect to the server while loading tax periods.',
      );
    }
  }

  // Upload a document to the backend.
  static Future<TaxDocument> uploadDocument({
    required List<int> fileBytes,
    required String fileName,
    required String category,
    required String taxPeriodId,
    required String taxYear,
    required String fileSize,
    required DocFileType fileType,
  }) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/api/documents'),
      );

      request.headers.addAll(_headers);

      request.fields['category'] = category;
      request.fields['taxPeriodId'] = taxPeriodId;

      // Set the correct MIME type for the selected file.
      final extension = fileName.split('.').last.toLowerCase();

      MediaType contentType;

      switch (extension) {
        case 'pdf':
          contentType = MediaType('application', 'pdf');
          break;
        case 'jpg':
        case 'jpeg':
          contentType = MediaType('image', 'jpeg');
          break;
        case 'png':
          contentType = MediaType('image', 'png');
          break;
        default:
          throw const DocumentServiceException(
            'Only PDF, JPG and PNG files are allowed.',
          );
      }

      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          fileBytes,
          filename: fileName,
          contentType: contentType,
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      final responseData = jsonDecode(response.body);

      if (response.statusCode != 201) {
        throw DocumentServiceException(
          responseData['message']?.toString() ?? 'Document upload failed.',
        );
      }

      final documentData = Map<String, dynamic>.from(
        responseData['data'] ?? {},
      );

      return TaxDocument(
        fileName: documentData['file_name']?.toString() ?? fileName,
        category: documentData['document_category']?.toString() ?? category,
        taxYear: documentData['tax_year']?.toString() ?? taxYear,
        fileSize: fileSize,
        fileType: fileType,
        documentId: documentData['document_id']?.toString(),
        taxPeriodId: documentData['tax_period_id']?.toString() ?? taxPeriodId,
      );
    } on DocumentServiceException {
      rethrow;
    } catch (e) {
      throw const DocumentServiceException(
        'Unable to upload the document. Please check your connection and try again.',
      );
    }
  }

  // Get uploaded documents from the backend.
  static Future<List<TaxDocument>> getDocuments() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/documents'),
        headers: _headers,
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode != 200) {
        throw DocumentServiceException(
          responseData['message']?.toString() ?? 'Unable to load documents.',
        );
      }

      final List<dynamic> documents = responseData['data'] ?? [];

      return documents.map((item) {
        final data = Map<String, dynamic>.from(item);

        final fileName = data['file_name']?.toString() ?? 'Unknown file';

        final extension = fileName.split('.').last.toLowerCase();

        final fileType = extension == 'pdf' ? DocFileType.pdf : DocFileType.img;

        final sizeInBytes =
            int.tryParse(data['file_size']?.toString() ?? '') ?? 0;

        String formattedSize;

        if (sizeInBytes >= 1024 * 1024) {
          formattedSize =
              '${(sizeInBytes / (1024 * 1024)).toStringAsFixed(2)} MB';
        } else {
          formattedSize = '${(sizeInBytes / 1024).toStringAsFixed(1)} KB';
        }

        return TaxDocument(
          fileName: fileName,
          category: data['document_category']?.toString() ?? 'Other',
          taxYear: data['tax_year']?.toString() ?? 'Unknown',
          fileSize: formattedSize,
          fileType: fileType,
          documentId: data['document_id']?.toString(),
          taxPeriodId: data['tax_period_id']?.toString(),
        );
      }).toList();
    } on DocumentServiceException {
      rethrow;
    } catch (e) {
      throw const DocumentServiceException(
        'Unable to load documents. Please check your connection.',
      );
    }
  }

  // Download an uploaded document from the backend.
  static Future<Uint8List> downloadDocument(String documentId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/documents/$documentId/file'),
        headers: _headers,
      );

      if (response.statusCode != 200) {
        String message = 'Unable to open document.';

        try {
          final responseData = jsonDecode(response.body);
          message = responseData['message']?.toString() ?? message;
        } catch (_) {
          // Keep the default error message.
        }

        throw DocumentServiceException(message);
      }

      return response.bodyBytes;
    } on DocumentServiceException {
      rethrow;
    } catch (e) {
      throw const DocumentServiceException(
        'Unable to download the document. Please check your connection.',
      );
    }
  }

  // Permanently delete an uploaded document from the backend.
  static Future<void> deleteDocument(String documentId) async {
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/api/documents/$documentId'),
        headers: _headers,
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode != 200) {
        throw DocumentServiceException(
          responseData['message']?.toString() ?? 'Unable to delete document.',
        );
      }
    } on DocumentServiceException {
      rethrow;
    } catch (e) {
      throw const DocumentServiceException(
        'Unable to delete the document. Please check your connection.',
      );
    }
  }
}
