import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'dart:io';

/// Service for extracting text from PDF files
class PdfService {
  /// Extract text content from a PDF file
  static Future<String> extractTextFromPdf(String filePath) async {
    try {
      final file = File(filePath);
      final bytes = await file.readAsBytes();
      final document = PdfDocument(inputBytes: bytes);

      final StringBuffer textBuffer = StringBuffer();
      for (int i = 0; i < document.pages.count; i++) {
        final page = document.pages[i];
        final text = PdfTextExtractor(document).extractText(
          startPageIndex: i,
          endPageIndex: i,
        );
        textBuffer.writeln(text);
        textBuffer.writeln('---'); // Page separator
      }

      final pageCount = document.pages.count;
      document.dispose();

      return textBuffer.toString().trim();
    } catch (e) {
      throw Exception('Failed to extract text from PDF: $e');
    }
  }

  /// Get page count from a PDF file
  static Future<int> getPageCount(String filePath) async {
    try {
      final file = File(filePath);
      final bytes = await file.readAsBytes();
      final document = PdfDocument(inputBytes: bytes);
      final count = document.pages.count;
      document.dispose();
      return count;
    } catch (e) {
      return 1;
    }
  }

  /// Extract text from a specific page range
  static Future<String> extractTextFromPages(
    String filePath, {
    required int startPage,
    required int endPage,
  }) async {
    try {
      final file = File(filePath);
      final bytes = await file.readAsBytes();
      final document = PdfDocument(inputBytes: bytes);

      final text = PdfTextExtractor(document).extractText(
        startPageIndex: startPage,
        endPageIndex: endPage,
      );

      document.dispose();
      return text;
    } catch (e) {
      throw Exception('Failed to extract text from pages: $e');
    }
  }
}
