import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/resume_upload_state.dart';
import '../services/file_metadata_service.dart';
import '../services/pdf_parser_service.dart';

/// AsyncNotifier for managing resume upload state and operations
class ResumeUploadController extends Notifier<ResumeUploadState> {
  final _fileMetadataService = FileMetadataService();
  final _pdfParserService = PdfParserService();

  @override
  ResumeUploadState build() {
    return const Initial();
  }

  /// Select a PDF file using file picker and extract metadata
  Future<void> selectFile() async {
    try {
      // Open file picker restricted to PDF files
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
      );

      // Check if user cancelled the picker
      if (result == null || result.files.isEmpty) {
        return;
      }

      final file = result.files.first;

      // Ensure we have a valid file path
      if (file.path == null) {
        state = const Error(message: 'Could not access the selected file');
        return;
      }

      // Extract file metadata
      final metadataMap = await _fileMetadataService.extractMetadata(
        file.path!,
      );

      final metadata = ResumeFileMetadata(
        fileName: metadataMap['fileName']!,
        fileSize: metadataMap['fileSize']!,
        filePath: metadataMap['filePath']!,
      );

      // Update state to FileSelected with metadata
      state = FileSelected(metadata);
    } catch (e) {
      state = Error(message: 'Failed to select file: ${e.toString()}');
    }
  }

  /// Process the selected PDF and extract text
  Future<void> processResume() async {
    // Only process if a file is selected
    if (state is! FileSelected) {
      return;
    }

    final currentMetadata = (state as FileSelected).metadata;

    try {
      // Update state to Parsing
      state = Parsing(currentMetadata);

      // Extract text from PDF
      final extractedText = await _pdfParserService.extractTextFromPdf(
        currentMetadata.filePath,
      );

      // Update state to Success
      state = Success(metadata: currentMetadata, extractedText: extractedText);
    } catch (e) {
      state = Error(
        message: 'Failed to process resume: ${e.toString()}',
        metadata: currentMetadata,
      );
    }
  }

  /// Remove the current file and reset to initial state
  void removeFile() {
    state = const Initial();
  }
}
