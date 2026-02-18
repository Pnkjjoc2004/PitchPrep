/// Model for individual interview question
class InterviewQuestion {
  final String type;
  final String question;
  final String intent;
  final String starHint;

  const InterviewQuestion({
    required this.type,
    required this.question,
    required this.intent,
    required this.starHint,
  });

  factory InterviewQuestion.fromJson(Map<String, dynamic> json) {
    return InterviewQuestion(
      type: json['type'] as String? ?? '',
      question: json['question'] as String? ?? '',
      intent: json['intent'] as String? ?? '',
      starHint: json['star_hint'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'question': question,
      'intent': intent,
      'star_hint': starHint,
    };
  }

  /// Get color for question type badge
  int getTypeColor() {
    switch (type.toLowerCase()) {
      case 'technical':
        return 0xFF1976D2; // Blue
      case 'behavioral':
        return 0xFF388E3C; // Green
      case 'project deep-dive':
        return 0xFF7B1FA2; // Purple
      default:
        return 0xFF000000; // Black
    }
  }
}
