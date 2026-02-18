/// Enum representing the different phases of a mock interview
enum InterviewPhase {
  /// Initial phase: AI is asking for technology/field and experience level
  initial,

  /// Ongoing phase: AI is asking interview questions one by one
  ongoing,

  /// Completed phase: Interview is finished, AI provides feedback
  completed;

  /// Get a human-readable description of the phase
  String get description {
    switch (this) {
      case InterviewPhase.initial:
        return 'Getting Started';
      case InterviewPhase.ongoing:
        return 'Interview in Progress';
      case InterviewPhase.completed:
        return 'Interview Completed';
    }
  }
}
