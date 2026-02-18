import 'package:flutter/foundation.dart';
import 'message.dart';
import 'interview_phase.dart';

/// Represents the complete state of the mock interview chat
@immutable
class ChatState {
  /// List of all messages in the conversation
  final List<Message> messages;

  /// Current phase of the interview
  final InterviewPhase phase;

  /// Technology/field the user wants to be interviewed for
  final String? userTech;

  /// Years of experience the user has
  final String? userExperience;

  /// Counter to track how many questions have been asked (max 10)
  final int questionsAsked;

  /// Whether the AI is currently typing/processing
  final bool isTyping;

  /// Counter to track penalties for weak/skipped answers
  final int penaltyCount;

  /// Live performance score (0–100, starts at 100)
  final int currentScore;

  const ChatState({
    required this.messages,
    required this.phase,
    this.userTech,
    this.userExperience,
    this.questionsAsked = 0,
    this.isTyping = false,
    this.penaltyCount = 0,
    this.currentScore = 100,
  });

  /// Initial state with greeting message
  factory ChatState.initial() {
    return ChatState(
      messages: [
        Message(
          id: '1',
          text:
              "Hello! I'm your AI Interviewer. To get started, please tell me which technology/field you want to be interviewed for and your years of experience.",
          isUser: false,
          timestamp: DateTime.now(),
        ),
      ],
      phase: InterviewPhase.initial,
    );
  }

  /// Create a copy of this state with updated fields
  ChatState copyWith({
    List<Message>? messages,
    InterviewPhase? phase,
    String? userTech,
    String? userExperience,
    int? questionsAsked,
    bool? isTyping,
    int? penaltyCount,
    int? currentScore,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      phase: phase ?? this.phase,
      userTech: userTech ?? this.userTech,
      userExperience: userExperience ?? this.userExperience,
      questionsAsked: questionsAsked ?? this.questionsAsked,
      isTyping: isTyping ?? this.isTyping,
      penaltyCount: penaltyCount ?? this.penaltyCount,
      currentScore: currentScore ?? this.currentScore,
    );
  }

  /// Add a new message to the chat
  ChatState addMessage(Message message) {
    return copyWith(messages: [...messages, message]);
  }

  /// Update the interview phase
  ChatState updatePhase(InterviewPhase newPhase) {
    return copyWith(phase: newPhase);
  }

  /// Set user context (tech and experience)
  ChatState setUserContext({required String tech, required String experience}) {
    return copyWith(userTech: tech, userExperience: experience);
  }

  /// Increment questions asked counter
  ChatState incrementQuestionsAsked() {
    return copyWith(questionsAsked: questionsAsked + 1);
  }

  /// Set typing indicator state
  ChatState setTyping(bool typing) {
    return copyWith(isTyping: typing);
  }

  /// Increment penalty counter for weak/skipped answers
  ChatState incrementPenaltyCount() {
    return copyWith(penaltyCount: penaltyCount + 1);
  }

  /// Adjust the live performance score by [points] (clamped to 0–100)
  ChatState adjustScore(int points) {
    return copyWith(currentScore: (currentScore + points).clamp(0, 100));
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ChatState &&
        listEquals(other.messages, messages) &&
        other.phase == phase &&
        other.userTech == userTech &&
        other.userExperience == userExperience &&
        other.questionsAsked == questionsAsked &&
        other.isTyping == isTyping &&
        other.penaltyCount == penaltyCount &&
        other.currentScore == currentScore;
  }

  @override
  int get hashCode {
    return Object.hash(
      Object.hashAll(messages),
      phase,
      userTech,
      userExperience,
      questionsAsked,
      isTyping,
      penaltyCount,
      currentScore,
    );
  }

  @override
  String toString() {
    return 'ChatState(messages: ${messages.length}, phase: $phase, userTech: $userTech, userExperience: $userExperience, questionsAsked: $questionsAsked, isTyping: $isTyping, penaltyCount: $penaltyCount, currentScore: $currentScore)';
  }
}
