import 'dart:io';
import 'package:syncfusion_flutter_pdf/pdf.dart';

/// Service for parsing PDF files and extracting text content
class PdfParserService {
  /// Extract raw text from a PDF file
  ///
  /// Throws [FileSystemException] if file cannot be read
  /// Throws [Exception] for invalid or corrupted PDF files
  Future<String> extractTextFromPdf(String filePath) async {
    try {
      // Load the PDF document from file
      final File file = File(filePath);

      if (!await file.exists()) {
        throw FileSystemException('File not found', filePath);
      }

      final bytes = await file.readAsBytes();

      // Load the PDF document
      final PdfDocument document = PdfDocument(inputBytes: bytes);

      // Create PDF text extractor
      final PdfTextExtractor extractor = PdfTextExtractor(document);

      // Extract all text from the document
      final String extractedText = extractor.extractText();

      // Dispose the document
      document.dispose();

      // Return trimmed text or a message if empty
      if (extractedText.trim().isEmpty) {
        return 'No text content found in the PDF. The document might contain only images or be empty.';
      }

      return extractedText.trim();
    } on FileSystemException catch (e) {
      throw Exception('Failed to read PDF file: ${e.message}');
    } catch (e) {
      throw Exception('Failed to parse PDF: ${e.toString()}');
    }
  }
}
