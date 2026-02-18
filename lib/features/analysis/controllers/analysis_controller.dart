import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/resume_analysis.dart';
import '../models/analysis_loading_state.dart';
import '../services/groq_service.dart';

/// AsyncNotifier for managing resume analysis state with loading messages
class AnalysisController extends AsyncNotifier<ResumeAnalysis> {
  final _groqService = GroqService();

  // StreamController to broadcast loading messages
  final _loadingMessageController = StreamController<String>.broadcast();
  Stream<String> get loadingMessageStream => _loadingMessageController.stream;

  String _currentLoadingMessage = '';
  String get currentLoadingMessage => _currentLoadingMessage;

  @override
  Future<ResumeAnalysis> build() async {
    // Return a default state - analysis not performed yet
    throw UnimplementedError('Call analyzeResume() to start analysis');
  }

  /// Update loading message and broadcast to listeners
  void _updateLoadingMessage(String message) {
    _currentLoadingMessage = message;
    _loadingMessageController.add(message);
  }

  /// Analyze resume text using Groq AI with progressive loading messages
  Future<void> analyzeResume(String resumeText) async {
    // Set loading state
    state = const AsyncValue.loading();

    // Start with initial message
    _updateLoadingMessage(AnalysisLoadingState.stages[0].message);

    try {
      // Create a completer to manage the API call
      final apiCompleter = Completer<ResumeAnalysis>();

      // Start the API call
      _groqService
          .analyzeResume(resumeText)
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
      // We'll update messages every 1.5 seconds to create a smooth narrative
      const updateInterval = Duration(milliseconds: 1500);

      for (int i = 1; i < AnalysisLoadingState.stages.length; i++) {
        // Wait for the interval
        await Future.delayed(updateInterval);

        // If API call is already done, break out
        if (apiCompleter.isCompleted) break;

        // Update to next message
        _updateLoadingMessage(AnalysisLoadingState.stages[i].message);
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

  /// Reset analysis state
  void reset() {
    state = const AsyncValue.loading();
    _currentLoadingMessage = '';
  }
}
