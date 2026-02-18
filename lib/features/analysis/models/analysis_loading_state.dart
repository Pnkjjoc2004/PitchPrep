/// Model to represent the loading state during resume analysis
class AnalysisLoadingState {
  final String message;
  final double progress;

  const AnalysisLoadingState({required this.message, required this.progress});

  /// Predefined loading messages at different stages
  static const List<AnalysisLoadingState> stages = [
    AnalysisLoadingState(message: 'Reading your resume...', progress: 0.0),
    AnalysisLoadingState(message: 'Extracting information...', progress: 0.25),
    AnalysisLoadingState(message: 'Structuring content...', progress: 0.50),
    AnalysisLoadingState(message: 'Building your portfolio...', progress: 0.75),
    AnalysisLoadingState(message: 'Almost ready...', progress: 0.95),
  ];
}
