import 'dart:io';
import 'package:path/path.dart' as path;

/// Service for extracting and formatting file metadata
class FileMetadataService {
  /// Extract file name from the full file path
  String getFileName(String filePath) {
    return path.basename(filePath);
  }

  /// Get file size in bytes
  Future<int> getFileSize(String filePath) async {
    final file = File(filePath);
    return await file.length();
  }

  /// Format file size from bytes to human-readable format (KB/MB)
  String formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      final kb = (bytes / 1024).toStringAsFixed(2);
      return '$kb KB';
    } else {
      final mb = (bytes / (1024 * 1024)).toStringAsFixed(2);
      return '$mb MB';
    }
  }

  /// Extract complete file metadata
  Future<Map<String, String>> extractMetadata(String filePath) async {
    final fileName = getFileName(filePath);
    final sizeInBytes = await getFileSize(filePath);
    final formattedSize = formatFileSize(sizeInBytes);

    return {
      'fileName': fileName,
      'fileSize': formattedSize,
      'filePath': filePath,
    };
  }
}
