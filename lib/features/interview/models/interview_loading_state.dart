/// Model to represent the loading state during interview question generation
class InterviewLoadingState {
  final String message;
  final double progress;

  const InterviewLoadingState({required this.message, required this.progress});

  /// Predefined loading messages at different stages
  static const List<InterviewLoadingState> stages = [
    InterviewLoadingState(message: 'Analyzing your profile...', progress: 0.0),
    InterviewLoadingState(message: 'Crafting questions...', progress: 0.25),
    InterviewLoadingState(message: 'Adding STAR hints...', progress: 0.50),
    InterviewLoadingState(message: 'Personalizing content...', progress: 0.75),
    InterviewLoadingState(message: 'Finalizing questions...', progress: 0.95),
  ];
}
