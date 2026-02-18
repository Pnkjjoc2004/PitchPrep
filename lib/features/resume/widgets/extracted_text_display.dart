import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Widget to display extracted text from PDF
class ExtractedTextDisplay extends StatelessWidget {
  final String extractedText;

  const ExtractedTextDisplay({super.key, required this.extractedText});

  void _copyToClipboard(BuildContext context) {
    Clipboard.setData(ClipboardData(text: extractedText));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Text copied to clipboard'),
        duration: Duration(seconds: 2),
        backgroundColor: Color(0xFF000000),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with copy button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Extracted Text',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF000000),
              ),
            ),
            IconButton(
              onPressed: () => _copyToClipboard(context),
              icon: const Icon(Icons.copy, size: 20),
              color: const Color(0xFF000000),
              tooltip: 'Copy to clipboard',
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Text display area
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 200, maxHeight: 400),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            border: Border.all(color: const Color(0xFF000000), width: 1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: SingleChildScrollView(
            child: SelectableText(
              extractedText,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Color(0xFF000000),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
