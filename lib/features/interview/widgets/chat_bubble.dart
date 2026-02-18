import 'package:flutter/material.dart';
import '../models/message.dart';

/// Chat bubble widget that displays a message
/// Styled differently based on whether it's from user or AI
class ChatBubble extends StatelessWidget {
  final Message message;

  const ChatBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: message.isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User messages on the right, AI messages on the left
          if (message.isUser) const Spacer(flex: 2),

          // The bubble container
          Flexible(
            flex: 7,
            child: Stack(
              children: [
                // Main bubble container
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: message.isUser
                        ? const Color(0xFF000000) // User: Black background
                        : const Color(0xFFFFFFFF), // AI: White background
                    border: message.isUser
                        ? null
                        : Border.all(
                            color: const Color(0xFF000000), // AI: Black border
                            width: 1,
                          ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Message text (selectable for copying)
                      SelectableText(
                        message.text,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          color: message.isUser
                              ? const Color(0xFFFFFFFF) // User: White text
                              : const Color(0xFF000000), // AI: Black text
                        ),
                      ),

                      // Timestamp
                      const SizedBox(height: 6),
                      SelectableText(
                        _formatTimestamp(message.timestamp),
                        style: TextStyle(
                          fontSize: 11,
                          color: message.isUser
                              ? const Color(0xFFFFFFFF).withOpacity(0.6)
                              : const Color(0xFF000000).withOpacity(0.4),
                        ),
                      ),
                    ],
                  ),
                ),

                // Warning icon for penalized messages (user only)
                if (message.isPenalized && message.isUser)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(
                          0xFFFF9800,
                        ).withOpacity(0.9), // Orange
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.warning_rounded,
                        size: 16,
                        color: Color(0xFFFFFFFF),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          if (!message.isUser) const Spacer(flex: 2),
        ],
      ),
    );
  }

  /// Format timestamp to show time only (HH:MM)
  String _formatTimestamp(DateTime timestamp) {
    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
