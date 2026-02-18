/// Represents metadata extracted from the selected PDF file
class ResumeFileMetadata {
  final String fileName;
  final String fileSize;
  final String filePath;

  const ResumeFileMetadata({
    required this.fileName,
    required this.fileSize,
    required this.filePath,
  });
}

/// Sealed class representing all possible states of resume upload
sealed class ResumeUploadState {
  const ResumeUploadState();
}

/// Initial state - no file selected
class Initial extends ResumeUploadState {
  const Initial();
}

/// File has been selected and metadata extracted
class FileSelected extends ResumeUploadState {
  final ResumeFileMetadata metadata;

  const FileSelected(this.metadata);
}

/// PDF parsing is in progress
class Parsing extends ResumeUploadState {
  final ResumeFileMetadata metadata;

  const Parsing(this.metadata);
}

/// PDF text extraction successful
class Success extends ResumeUploadState {
  final ResumeFileMetadata metadata;
  final String extractedText;

  const Success({required this.metadata, required this.extractedText});
}

/// Error occurred during file selection or parsing
class Error extends ResumeUploadState {
  final String message;
  final ResumeFileMetadata? metadata;

  const Error({required this.message, this.metadata});
}
