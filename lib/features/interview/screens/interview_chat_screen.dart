import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/chat_provider.dart';
import '../models/message.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/typing_indicator.dart';
import '../widgets/chat_input_field.dart';
import '../../analysis/models/rate_limit_exception.dart';

/// Main screen for AI Mock Interview chat
class InterviewChatScreen extends ConsumerStatefulWidget {
  const InterviewChatScreen({super.key});

  @override
  ConsumerState<InterviewChatScreen> createState() =>
      _InterviewChatScreenState();
}

class _InterviewChatScreenState extends ConsumerState<InterviewChatScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Scroll to the bottom of the chat
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      // Add a small delay to ensure the new message is rendered
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatStateAsync = ref.watch(chatControllerProvider);
    final chatController = ref.read(chatControllerProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFFFF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF000000)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'AI Mock Interview',
          style: TextStyle(
            color: Color(0xFF000000),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: const Color(0xFF000000).withOpacity(0.1),
            height: 1,
          ),
        ),
      ),
      body: chatStateAsync.when(
        data: (chatState) {
          // Auto-scroll when new messages arrive
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _scrollToBottom();
          });

          return Column(
            children: [
              // Chat messages list
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  itemCount: chatState.messages.length,
                  itemBuilder: (context, index) {
                    final message = chatState.messages[index];
                    return ChatBubble(message: message);
                  },
                ),
              ),

              // Typing indicator
              if (chatState.isTyping) const TypingIndicator(),

              // Input field
              ChatInputField(
                onSend: (message) {
                  // Check if message is exactly "next" (case-insensitive)
                  if (message.trim().toLowerCase() == 'next') {
                    // Handle locally without API call
                    chatController.handleLocalSkip(message);
                  } else {
                    // Normal flow - send to API
                    chatController.sendMessage(message);
                  }
                },
                enabled: !chatState.isTyping,
              ),
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFF000000)),
        ),
        error: (error, stack) {
          // Only show error UI for critical exceptions
          final isCriticalError =
              error is RateLimitException ||
              error is SocketException ||
              error is http.ClientException ||
              error.toString().contains('500') ||
              error.toString().contains('503') ||
              error.toString().contains('504') ||
              error.toString().contains('Network error');

          if (!isCriticalError) {
            // Non-critical error - show minimal feedback
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF000000)),
            );
          }

          // Critical error - show full error UI
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: Color(0xFFD32F2F),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    error is RateLimitException
                        ? 'Rate limit reached. Please wait a moment before trying again.'
                        : 'Connection error: ${error.toString()}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF000000),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      ref.invalidate(chatControllerProvider);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF000000),
                      foregroundColor: const Color(0xFFFFFFFF),
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
