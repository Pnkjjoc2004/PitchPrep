import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/interview_questions_response.dart';
import '../providers/interview_question_provider.dart';
import '../widgets/question_card.dart';
import '../../analysis/widgets/rate_limit_countdown.dart';

/// Screen to display AI-generated interview questions
class InterviewQuestionsScreen extends ConsumerStatefulWidget {
  final String resumeText;
  final String mainSkill;

  const InterviewQuestionsScreen({
    super.key,
    required this.resumeText,
    required this.mainSkill,
  });

  @override
  ConsumerState<InterviewQuestionsScreen> createState() =>
      _InterviewQuestionsScreenState();
}

class _InterviewQuestionsScreenState
    extends ConsumerState<InterviewQuestionsScreen> {
  @override
  void initState() {
    super.initState();
    // Trigger question generation only if not already completed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final currentState = ref.read(interviewQuestionControllerProvider);
      // Only generate if result not already available
      if (currentState is! AsyncData) {
        ref
            .read(interviewQuestionControllerProvider.notifier)
            .generateQuestions(
              resumeText: widget.resumeText,
              mainSkill: widget.mainSkill,
            );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final questionsState = ref.watch(interviewQuestionControllerProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFFFFFFF)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Interview Questions',
          style: TextStyle(
            color: Color(0xFFFFFFFF),
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: questionsState.when(
          data: (response) => _buildQuestionsContent(response),
          loading: () => _buildLoadingState(),
          error: (error, stack) => _buildErrorState(error),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Color(0xFF000000), strokeWidth: 3),
          SizedBox(height: 24),
          Text(
            'Generating personalized questions...',
            style: TextStyle(fontSize: 16, color: Color(0xFF000000)),
          ),
          SizedBox(height: 8),
          Text(
            'This may take a few moments',
            style: TextStyle(fontSize: 14, color: Color(0xFF666666)),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(Object error) {
    // Check if this is a rate limit error
    final isRateLimit = error.toString().contains('Rate limit reached');
    final retryAfterMatch = RegExp(
      r'(\d+) seconds',
    ).firstMatch(error.toString());
    final retryAfter = retryAfterMatch != null
        ? int.tryParse(retryAfterMatch.group(1) ?? '60') ?? 60
        : 60;

    if (isRateLimit) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: RateLimitCountdown(
            initialSeconds: retryAfter,
            onRetry: () {
              ref
                  .read(interviewQuestionControllerProvider.notifier)
                  .generateQuestions(
                    resumeText: widget.resumeText,
                    mainSkill: widget.mainSkill,
                  );
            },
          ),
        ),
      );
    }

    // Generic error state
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Color(0xFFD32F2F)),
            const SizedBox(height: 24),
            const Text(
              'Generation Failed',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFF000000),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Color(0xFF666666)),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                ref
                    .read(interviewQuestionControllerProvider.notifier)
                    .generateQuestions(
                      resumeText: widget.resumeText,
                      mainSkill: widget.mainSkill,
                    );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF000000),
                foregroundColor: const Color(0xFFFFFFFF),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Retry Generation',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionsContent(InterviewQuestionsResponse response) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Role chip
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF000000),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(
                response.mainRole,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFFFFFFF),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),

          // Instructions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF000000).withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 20,
                  color: Color(0xFF000000),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Tap any question card to reveal interviewer intent and STAR method hints',
                    style: TextStyle(
                      fontSize: 13,
                      color: const Color(0xFF000000).withValues(alpha: 0.75),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Questions count
          Text(
            '${response.questions.length} Questions',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF000000),
            ),
          ),
          const SizedBox(height: 16),

          // Question cards
          ...response.questions.asMap().entries.map((entry) {
            return QuestionCard(question: entry.value, index: entry.key);
          }),

          const SizedBox(height: 80), // Extra padding for bottom
        ],
      ),
    );
  }
}
