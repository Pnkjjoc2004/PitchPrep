import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_state.dart';
import '../models/message.dart';
import '../models/interview_phase.dart';
import '../services/mock_interview_service.dart';
import '../../analysis/models/rate_limit_exception.dart';

/// Controller for managing mock interview chat state
class ChatController extends AsyncNotifier<ChatState> {
  final MockInterviewService _service = MockInterviewService();

  @override
  Future<ChatState> build() async {
    // Initialize with greeting message
    return ChatState.initial();
  }

  /// Send a user message and get AI response
  Future<void> sendMessage(String userMessage) async {
    final currentState = state.value;
    if (currentState == null) return;

    // Add user message to chat
    final userMsg = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: userMessage,
      isUser: true,
      timestamp: DateTime.now(),
      isPenalized: _sanitizeInput(userMessage),
    );

    // Check if this is a penalized response
    final isPenalty = userMsg.isPenalized;

    // Update state with user message
    ChatState updatedState = currentState.addMessage(userMsg);

    // If penalized, increment penalty count
    if (isPenalty) {
      updatedState = updatedState.incrementPenaltyCount();
    }

    state = AsyncValue.data(updatedState.setTyping(true));

    try {
      // Handle based on current phase
      switch (currentState.phase) {
        case InterviewPhase.initial:
          await _handleInitialPhase(
            userMessage,
            state.value!.messages.last.isPenalized,
          );
          break;

        case InterviewPhase.ongoing:
          await _handleOngoingPhase(
            userMessage,
            state.value!.messages.last.isPenalized,
          );
          break;

        case InterviewPhase.completed:
          await _handleCompletedPhase();
          break;
      }
    } on RateLimitException catch (e, stack) {
      // Critical: Rate limit exception - show error UI
      state = AsyncValue.error(e, stack);
    } on http.ClientException catch (e, stack) {
      // Critical: Network error - show error UI
      state = AsyncValue.error(e, stack);
    } on SocketException catch (e, stack) {
      // Critical: Socket/connection error - show error UI
      state = AsyncValue.error(e, stack);
    } catch (e, stack) {
      // Check if it's a server error (contains specific keywords)
      if (e.toString().contains('500') ||
          e.toString().contains('503') ||
          e.toString().contains('504')) {
        // Critical: Server error - show error UI
        state = AsyncValue.error(e, stack);
      } else {
        // Non-critical error: Keep state as AsyncData, turn off typing
        // Don't add error message to chat - just stop processing
        if (state.value != null) {
          state = AsyncValue.data(state.value!.setTyping(false));
        }
      }
    }
  }

  /// Handle initial phase: Extract tech and experience from user message
  Future<void> _handleInitialPhase(String userMessage, bool isPenalized) async {
    final currentState = state.value!;

    // Get system prompt for initial phase
    final systemPrompt = _service.getInitialPhasePrompt();

    // Send to AI
    final aiResponse = await _service.sendChatMessage(
      systemPrompt: systemPrompt,
      conversationHistory: currentState.messages,
    );

    // Parse tech and experience from user message (simple extraction)
    // In a real app, you might use the AI to extract this more reliably
    final techAndExp = _extractTechAndExperience(userMessage);

    // Add AI response
    final aiMsg = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: aiResponse,
      isUser: false,
      timestamp: DateTime.now(),
    );

    // Update state with AI response and transition to ONGOING phase
    state = AsyncValue.data(
      currentState
          .addMessage(aiMsg)
          .setUserContext(
            tech: techAndExp['tech']!,
            experience: techAndExp['experience']!,
          )
          .updatePhase(InterviewPhase.ongoing)
          .setTyping(false),
    );

    // Automatically ask the first question
    await _askNextQuestion();
  }

  /// Handle ongoing phase: Process answer and ask next question
  Future<void> _handleOngoingPhase(String userMessage, bool isPenalized) async {
    final currentState = state.value!;

    // Check if we've reached 10 questions
    if (currentState.questionsAsked >= 10) {
      // Transition to completed phase
      await _provideCompletionFeedback();
      return;
    }

    // If this was a penalized answer, acknowledge it before asking next question
    if (isPenalized) {
      // Set typing indicator for penalty acknowledgment
      state = AsyncValue.data(currentState.setTyping(true));

      // Get penalty acknowledgment from AI
      final systemPrompt =
          '''You are a senior tech lead conducting an interview.
The candidate just provided a low-effort answer (either too short or used words like "skip", "next", or "don't know").

Respond with: "You have chosen to skip this question. This will negatively impact your final score."

Then immediately ask the next question.''';

      final aiResponse = await _service.sendChatMessage(
        systemPrompt: systemPrompt,
        conversationHistory: currentState.messages,
      );

      final penaltyMsg = Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: aiResponse,
        isUser: false,
        timestamp: DateTime.now(),
      );

      state = AsyncValue.data(
        currentState.addMessage(penaltyMsg).adjustScore(-10).setTyping(false),
      );

      // Continue to ask next question
      await _askNextQuestion();
      return;
    }

    // Ask next question
    await _askNextQuestion();
  }

  /// Handle completed phase: Interview is over
  Future<void> _handleCompletedPhase() async {
    final currentState = state.value!;

    // Add a message saying interview is complete
    final msg = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: 'The interview has been completed. Thank you for participating!',
      isUser: false,
      timestamp: DateTime.now(),
    );

    state = AsyncValue.data(currentState.addMessage(msg).setTyping(false));
  }

  /// Ask the next interview question
  Future<void> _askNextQuestion() async {
    final currentState = state.value!;

    if (currentState.userTech == null || currentState.userExperience == null) {
      return;
    }

    // Set typing indicator
    state = AsyncValue.data(currentState.setTyping(true));

    // Get system prompt for ongoing phase
    final systemPrompt = _service.getOngoingPhasePrompt(
      userTech: currentState.userTech!,
      userExperience: currentState.userExperience!,
      questionsAsked: currentState.questionsAsked,
      penaltyCount: currentState.penaltyCount,
    );

    // Send to AI
    final aiResponse = await _service.sendChatMessage(
      systemPrompt: systemPrompt,
      conversationHistory: currentState.messages,
    );

    // Add AI response
    final aiMsg = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: aiResponse,
      isUser: false,
      timestamp: DateTime.now(),
    );

    // Check for positive feedback and adjust score
    final scoreBoost = _containsPositiveFeedback(aiResponse) ? 5 : 0;

    // Increment questions asked and apply score boost
    state = AsyncValue.data(
      currentState
          .addMessage(aiMsg)
          .incrementQuestionsAsked()
          .adjustScore(scoreBoost)
          .setTyping(false),
    );

    // Fire-and-forget: generate ideal answer in the background
    _fetchAndAttachIdealAnswer(aiMsg.id, aiResponse);
  }

  /// Background: generate the ideal answer for a question and attach it
  Future<void> _fetchAndAttachIdealAnswer(
    String messageId,
    String questionText,
  ) async {
    try {
      final currentState = state.value;
      if (currentState == null ||
          currentState.userTech == null ||
          currentState.userExperience == null) {
        return;
      }

      final idealAnswer = await _service.generateIdealAnswer(
        question: questionText,
        userTech: currentState.userTech!,
        userExperience: currentState.userExperience!,
      );

      _updateMessageIdealAnswer(messageId, idealAnswer);
    } catch (_) {
      // Non-critical — silently ignore if ideal answer generation fails
    }
  }

  /// Update a specific message's idealAnswer in the current state
  void _updateMessageIdealAnswer(String messageId, String idealAnswer) {
    final currentState = state.value;
    if (currentState == null) return;

    final updatedMessages = currentState.messages.map((msg) {
      if (msg.id == messageId) {
        return msg.copyWith(idealAnswer: idealAnswer);
      }
      return msg;
    }).toList();

    state = AsyncValue.data(currentState.copyWith(messages: updatedMessages));
  }

  /// Provide final feedback when interview is completed
  Future<void> _provideCompletionFeedback() async {
    final currentState = state.value!;

    // Set typing indicator
    state = AsyncValue.data(
      currentState.updatePhase(InterviewPhase.completed).setTyping(true),
    );

    // Get system prompt for completed phase
    final systemPrompt = _service.getCompletedPhasePrompt(
      userTech: currentState.userTech!,
      userExperience: currentState.userExperience!,
      penaltyCount: currentState.penaltyCount,
    );

    // Send to AI for final feedback
    final aiResponse = await _service.sendChatMessage(
      systemPrompt: systemPrompt,
      conversationHistory: currentState.messages,
    );

    // Add feedback message
    final feedbackMsg = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: aiResponse,
      isUser: false,
      timestamp: DateTime.now(),
    );

    state = AsyncValue.data(
      currentState.addMessage(feedbackMsg).setTyping(false),
    );
  }

  /// Extract technology and experience from user message
  /// This is a simple extraction - in production you might use AI or regex
  Map<String, String> _extractTechAndExperience(String message) {
    final lowerMessage = message.toLowerCase();

    // Default values
    String tech = 'Software Development';
    String experience = '0-2 years';

    // Try to extract tech (look for common keywords)
    if (lowerMessage.contains('flutter')) {
      tech = 'Flutter Developer';
    } else if (lowerMessage.contains('react')) {
      tech = 'React Developer';
    } else if (lowerMessage.contains('python')) {
      tech = 'Python Developer';
    } else if (lowerMessage.contains('java')) {
      tech = 'Java Developer';
    } else if (lowerMessage.contains('javascript') ||
        lowerMessage.contains('js')) {
      tech = 'JavaScript Developer';
    } else if (lowerMessage.contains('android')) {
      tech = 'Android Developer';
    } else if (lowerMessage.contains('ios')) {
      tech = 'iOS Developer';
    } else if (lowerMessage.contains('web')) {
      tech = 'Web Developer';
    } else if (lowerMessage.contains('full stack')) {
      tech = 'Full Stack Developer';
    } else if (lowerMessage.contains('backend') ||
        lowerMessage.contains('back-end')) {
      tech = 'Backend Developer';
    } else if (lowerMessage.contains('frontend') ||
        lowerMessage.contains('front-end')) {
      tech = 'Frontend Developer';
    } else if (lowerMessage.contains('data')) {
      tech = 'Data Science';
    } else if (lowerMessage.contains('devops')) {
      tech = 'DevOps Engineer';
    }

    // Try to extract experience (look for numbers)
    final expRegex = RegExp(r'(\d+)\s*(?:year|yr)');
    final match = expRegex.firstMatch(lowerMessage);
    if (match != null) {
      final years = int.parse(match.group(1)!);
      if (years == 0 || years == 1) {
        experience = '0-1 years';
      } else if (years <= 2) {
        experience = '1-2 years';
      } else if (years <= 5) {
        experience = '$years years';
      } else {
        experience = '$years+ years';
      }
    } else if (lowerMessage.contains('fresher') ||
        lowerMessage.contains('beginner') ||
        lowerMessage.contains('entry')) {
      experience = '0-1 years';
    } else if (lowerMessage.contains('senior') ||
        lowerMessage.contains('experienced')) {
      experience = '5+ years';
    }

    return {'tech': tech, 'experience': experience};
  }

  /// Sanitize user input to check for low-effort/evasive answers
  /// Returns true if the input should trigger a penalty
  bool _sanitizeInput(String input) {
    final trimmedInput = input.trim();

    // Check if input is too short (less than 10 characters)
    if (trimmedInput.length < 10) {
      return true;
    }

    // Check for evasive words/phrases
    final lowerInput = trimmedInput.toLowerCase();
    final evasivePatterns = [
      'next',
      'skip',
      "don't know",
      'dont know',
      "don't",
      'idk',
      'pass',
      'dunno',
    ];

    for (final pattern in evasivePatterns) {
      if (lowerInput.contains(pattern)) {
        return true;
      }
    }

    return false;
  }

  /// Handle local skip when user types "next" without calling API
  Future<void> handleLocalSkip(String userInput) async {
    final currentState = state.value;
    if (currentState == null) return;

    // Add penalized user message
    final userMsg = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: userInput,
      isUser: true,
      timestamp: DateTime.now(),
      isPenalized: true,
    );

    // Add system response about skipping
    final systemMsg = Message(
      id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
      text:
          'You skipped this question. Proceeding to the next topic (Score penalized).',
      isUser: false,
      timestamp: DateTime.now(),
    );

    // Update state with both messages, increment penalty, and deduct score
    state = AsyncValue.data(
      currentState
          .addMessage(userMsg)
          .addMessage(systemMsg)
          .incrementPenaltyCount()
          .adjustScore(-10),
    );

    // Automatically ask the next question
    await _askNextQuestion();
  }

  /// Check if AI response contains positive feedback keywords
  bool _containsPositiveFeedback(String response) {
    final lower = response.toLowerCase();
    const positiveKeywords = [
      'strong answer',
      'excellent',
      'great answer',
      'well done',
      'good answer',
      'impressive',
      'spot on',
      'perfectly',
      'exactly right',
      'very good',
    ];
    return positiveKeywords.any((keyword) => lower.contains(keyword));
  }
}
