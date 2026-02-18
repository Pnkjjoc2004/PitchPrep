import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/chat_controller.dart';
import '../models/chat_state.dart';

/// Provider for the chat controller
final chatControllerProvider = AsyncNotifierProvider<ChatController, ChatState>(
  () {
    return ChatController();
  },
);
