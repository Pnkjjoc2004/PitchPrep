import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/interview_question_controller.dart';
import '../models/interview_questions_response.dart';

/// Provider for Interview Questions Controller
final interviewQuestionControllerProvider =
    AsyncNotifierProvider<
      InterviewQuestionController,
      InterviewQuestionsResponse
    >(InterviewQuestionController.new);
