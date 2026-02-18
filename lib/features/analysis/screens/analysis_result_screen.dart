import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/resume_analysis.dart';
import '../providers/analysis_provider.dart';
import '../widgets/score_card.dart';
import '../widgets/section_header.dart';
import '../widgets/impact_suggestion_card.dart';
import '../widgets/rate_limit_countdown.dart';
import '../../interview/screens/interview_questions_screen.dart';
import '../../interview/providers/interview_question_provider.dart';

/// Screen to display AI-powered resume analysis results
class AnalysisResultScreen extends ConsumerStatefulWidget {
  final String resumeText;

  const AnalysisResultScreen({super.key, required this.resumeText});

  @override
  ConsumerState<AnalysisResultScreen> createState() =>
      _AnalysisResultScreenState();
}

class _AnalysisResultScreenState extends ConsumerState<AnalysisResultScreen> {
  @override
  void initState() {
    super.initState();
    // Trigger analysis only if not already completed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final currentState = ref.read(analysisControllerProvider);
      // Only analyze if result not already available
      if (currentState is! AsyncData) {
        ref
            .read(analysisControllerProvider.notifier)
            .analyzeResume(widget.resumeText);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final analysisState = ref.watch(analysisControllerProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFFFFFFF)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Resume Analysis',
          style: TextStyle(
            color: Color(0xFFFFFFFF),
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Main content
          SafeArea(
            child: analysisState.when(
              data: (analysis) => _buildAnalysisContent(context, analysis),
              loading: () => _buildLoadingState(),
              error: (error, stack) => _buildErrorState(context, ref, error),
            ),
          ),
          // Sticky bottom button (only show when data is loaded)
          if (analysisState is AsyncData)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFFFF),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF000000).withValues(alpha: 0.1),
                      offset: const Offset(0, -2),
                      blurRadius: 8,
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: _InterviewQuestionsButton(
                  resumeText: widget.resumeText,
                  mainSkill: (analysisState as AsyncData).value.mainRole,
                ),
              ),
            ),
        ],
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
            'Analyzing your resume...',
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

  Widget _buildErrorState(BuildContext context, WidgetRef ref, Object error) {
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
                  .read(analysisControllerProvider.notifier)
                  .analyzeResume(widget.resumeText);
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
              'Analysis Failed',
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
                    .read(analysisControllerProvider.notifier)
                    .analyzeResume(widget.resumeText);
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
                'Retry Analysis',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalysisContent(BuildContext context, ResumeAnalysis analysis) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        24,
        24,
        24,
        100,
      ), // Extra bottom padding for sticky button
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ATS Score Card
          ScoreCard(
            score: analysis.atsScore,
            interpretation: analysis.getScoreInterpretation(),
          ),

          const SizedBox(height: 32),

          // Strengths Section
          if (analysis.strengths.isNotEmpty) ...[
            SectionHeader(
              icon: Icons.check_circle_outline,
              title: 'Strengths',
              count: analysis.strengths.length,
            ),
            ...analysis.strengths.map(
              (strength) => _buildListItem(
                strength,
                Icons.check_circle,
                const Color(0xFF2E7D32),
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Missing Skills Section
          if (analysis.missingSkills.isNotEmpty) ...[
            SectionHeader(
              icon: Icons.warning_amber_outlined,
              title: 'Missing Skills',
              count: analysis.missingSkills.length,
            ),
            ...analysis.missingSkills.map(
              (skill) => _buildListItem(
                skill,
                Icons.add_circle_outline,
                const Color(0xFFF57C00),
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Impact Suggestions Section
          if (analysis.impactSuggestions.isNotEmpty) ...[
            SectionHeader(
              icon: Icons.lightbulb_outline,
              title: 'Impact Suggestions',
              count: analysis.impactSuggestions.length,
            ),
            const SizedBox(height: 8),
            ...analysis.impactSuggestions.asMap().entries.map(
              (entry) => ImpactSuggestionCard(
                suggestion: entry.value,
                index: entry.key,
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Optimization Tips Section
          if (analysis.optimizationTips.isNotEmpty) ...[
            SectionHeader(
              icon: Icons.tips_and_updates_outlined,
              title: 'Optimization Tips',
              count: analysis.optimizationTips.length,
            ),
            ...analysis.optimizationTips.asMap().entries.map(
              (entry) => _buildNumberedItem(entry.key + 1, entry.value),
            ),
          ],

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildListItem(String text, IconData icon, Color iconColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                height: 1.5,
                color: Color(0xFF000000),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNumberedItem(int number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: const Color(0xFF000000).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              '$number',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF000000),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                height: 1.5,
                color: Color(0xFF000000),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Interview Questions button with dynamic loading messages and pulse animation
class _InterviewQuestionsButton extends ConsumerStatefulWidget {
  final String resumeText;
  final String mainSkill;

  const _InterviewQuestionsButton({
    required this.resumeText,
    required this.mainSkill,
  });

  @override
  ConsumerState<_InterviewQuestionsButton> createState() =>
      _InterviewQuestionsButtonState();
}

class _InterviewQuestionsButtonState
    extends ConsumerState<_InterviewQuestionsButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    // Set up pulse animation
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 0.85).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleQuestionGeneration() async {
    final controller = ref.read(interviewQuestionControllerProvider.notifier);

    // Trigger question generation
    await controller.generateQuestions(
      resumeText: widget.resumeText,
      mainSkill: widget.mainSkill,
    );

    // Check if generation was successful
    final questionsState = ref.read(interviewQuestionControllerProvider);
    if (questionsState is AsyncData && mounted) {
      // Auto-navigate to questions screen on success
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => InterviewQuestionsScreen(
            resumeText: widget.resumeText,
            mainSkill: widget.mainSkill,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final questionsState = ref.watch(interviewQuestionControllerProvider);
    final controller = ref.read(interviewQuestionControllerProvider.notifier);
    final isLoading = questionsState is AsyncLoading;
    final loadingMessage = controller.currentLoadingMessage;

    return ElevatedButton(
      onPressed: isLoading ? null : _handleQuestionGeneration,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF000000),
        foregroundColor: const Color(0xFFFFFFFF),
        disabledBackgroundColor: const Color(0xFF000000),
        disabledForegroundColor: const Color(0xFFFFFFFF),
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
      child: isLoading
          ? AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Opacity(
                  opacity: _pulseAnimation.value,
                  child: Text(
                    loadingMessage,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              },
            )
          : const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.quiz_outlined, size: 24),
                SizedBox(width: 12),
                Text(
                  'Get Interview Questions',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ],
            ),
    );
  }
}
