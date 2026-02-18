import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/interview_questions_response.dart';
import '../models/interview_loading_state.dart';
import '../services/interview_question_service.dart';

/// AsyncNotifier for managing interview questions state with loading messages
class InterviewQuestionController
    extends AsyncNotifier<InterviewQuestionsResponse> {
  final _service = InterviewQuestionService();

  // StreamController to broadcast loading messages
  final _loadingMessageController = StreamController<String>.broadcast();
  Stream<String> get loadingMessageStream => _loadingMessageController.stream;

  String _currentLoadingMessage = '';
  String get currentLoadingMessage => _currentLoadingMessage;

  @override
  Future<InterviewQuestionsResponse> build() async {
    // Return uninitialized state
    throw UnimplementedError('Call generateQuestions() to start generation');
  }

  /// Update loading message and broadcast to listeners
  void _updateLoadingMessage(String message) {
    _currentLoadingMessage = message;
    _loadingMessageController.add(message);
  }

  /// Generate interview questions with progressive loading messages
  Future<void> generateQuestions({
    required String resumeText,
    required String mainSkill,
  }) async {
    // Set loading state
    state = const AsyncValue.loading();

    // Start with initial message
    _updateLoadingMessage(InterviewLoadingState.stages[0].message);

    try {
      // Create a completer to manage the API call
      final apiCompleter = Completer<InterviewQuestionsResponse>();

      // Start the API call
      _service
          .generateQuestions(resumeText: resumeText, mainSkill: mainSkill)
          .then((result) {
            if (!apiCompleter.isCompleted) {
              apiCompleter.complete(result);
            }
          })
          .catchError((error) {
            if (!apiCompleter.isCompleted) {
              apiCompleter.completeError(error);
            }
          });

      // Update loading messages at intervals
      const updateInterval = Duration(milliseconds: 1500);

      for (int i = 1; i < InterviewLoadingState.stages.length; i++) {
        // Wait for the interval
        await Future.delayed(updateInterval);

        // If API call is already done, break out
        if (apiCompleter.isCompleted) break;

        // Update to next message
        _updateLoadingMessage(InterviewLoadingState.stages[i].message);
      }

      // Wait for API call to complete
      final result = await apiCompleter.future;
      state = AsyncValue.data(result);

      // Clear loading message on success
      _currentLoadingMessage = '';
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);

      // Clear loading message on error
      _currentLoadingMessage = '';
    }
  }

  /// Reset state
  void reset() {
    state = const AsyncValue.loading();
    _currentLoadingMessage = '';
  }
}
