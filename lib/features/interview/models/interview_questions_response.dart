import 'interview_question.dart';

/// Model for complete interview questions response
class InterviewQuestionsResponse {
  final String mainRole;
  final List<InterviewQuestion> questions;

  const InterviewQuestionsResponse({
    required this.mainRole,
    required this.questions,
  });

  factory InterviewQuestionsResponse.fromJson(Map<String, dynamic> json) {
    return InterviewQuestionsResponse(
      mainRole: json['main_role'] as String? ?? 'Professional',
      questions:
          (json['questions'] as List<dynamic>?)
              ?.map(
                (e) => InterviewQuestion.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'main_role': mainRole,
      'questions': questions.map((e) => e.toJson()).toList(),
    };
  }
}
