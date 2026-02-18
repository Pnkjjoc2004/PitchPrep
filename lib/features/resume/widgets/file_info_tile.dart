import 'package:flutter/material.dart';
import '../models/resume_upload_state.dart';

/// Widget to display file metadata with a remove button
class FileInfoTile extends StatelessWidget {
  final ResumeFileMetadata metadata;
  final VoidCallback onRemove;

  const FileInfoTile({
    super.key,
    required this.metadata,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        border: Border.all(
          color: const Color(0xFF000000).withOpacity(0.2),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          // PDF Icon
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF000000).withOpacity(0.05),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(
              Icons.picture_as_pdf,
              size: 32,
              color: Color(0xFF000000),
            ),
          ),
          const SizedBox(width: 16),

          // File Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  metadata.fileName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF000000),
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const SizedBox(height: 4),
                Text(
                  metadata.fileSize,
                  style: TextStyle(
                    fontSize: 14,
                    color: const Color(0xFF000000).withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),

          // Remove Button
          IconButton(
            onPressed: onRemove,
            icon: const Icon(Icons.close, color: Color(0xFF000000)),
            tooltip: 'Remove file',
          ),
        ],
      ),
    );
  }
}
