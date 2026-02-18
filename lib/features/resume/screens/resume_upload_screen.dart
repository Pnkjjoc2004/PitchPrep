import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/resume_upload_state.dart';
import '../providers/resume_upload_provider.dart';
import '../widgets/upload_card.dart';
import '../widgets/file_info_tile.dart';
import '../widgets/process_button.dart';
import '../widgets/extracted_text_display.dart';
import '../../analysis/screens/analysis_result_screen.dart';
import '../../analysis/providers/analysis_provider.dart';
import '../../interview/screens/interview_chat_screen.dart';

/// Main screen for resume upload and preview functionality
class ResumeUploadScreen extends ConsumerWidget {
  const ResumeUploadScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(resumeUploadControllerProvider);
    final controller = ref.read(resumeUploadControllerProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset('assets/images/pitch-prep-logo.png', height: 40),
                  IconButton(
                    icon: const Icon(Icons.menu),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            SizedBox(height: MediaQuery.of(context).size.height * 0.06),
            // Custom Header Section
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: const Text(
                      'PITCHPREP',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF000000),
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Get AI-powered insights to improve your resume and land your dream job',
                    style: TextStyle(
                      fontSize: 14,
                      color: const Color(0xFF000000).withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),

                    // Upload area or file info
                    if (state is Initial)
                      UploadCard(onTap: controller.selectFile)
                    else if (state is FileSelected ||
                        state is Parsing ||
                        state is Success ||
                        state is Error)
                      _buildFileSection(state, controller),

                    const SizedBox(height: 20),

                    // Upload Guidelines Section (only show when no file selected)
                    if (state is Initial) ...[
                      _buildUploadGuidelines(),
                      const SizedBox(height: 24),

                      // Start Mock Interview Button
                      _buildMockInterviewButton(context),
                      const SizedBox(height: 24),
                    ],

                    // Process button (only show when file is selected)
                    if (state is FileSelected ||
                        state is Error && state.metadata != null)
                      ProcessButton(
                        onPressed: controller.processResume,
                        isLoading: false,
                      )
                    else if (state is Parsing)
                      const ProcessButton(onPressed: null, isLoading: true),

                    const SizedBox(height: 24),

                    // Display extracted text on success
                    if (state is Success)
                      ExtractedTextDisplay(extractedText: state.extractedText),

                    const SizedBox(height: 24),

                    // Display error message
                    if (state is Error) _buildErrorMessage(state.message),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // AI Analysis button at bottom (show after successful extraction)
            if (state is Success)
              Padding(
                padding: const EdgeInsets.all(24),
                child: _AIAnalysisButton(resumeText: state.extractedText),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFileSection(ResumeUploadState state, controller) {
    ResumeFileMetadata? metadata;

    if (state is FileSelected) {
      metadata = state.metadata;
    } else if (state is Parsing) {
      metadata = state.metadata;
    } else if (state is Success) {
      metadata = state.metadata;
    } else if (state is Error && state.metadata != null) {
      metadata = state.metadata;
    }

    if (metadata == null) {
      return const SizedBox.shrink();
    }

    return FileInfoTile(metadata: metadata, onRemove: controller.removeFile);
  }

  Widget _buildErrorMessage(String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE),
        border: Border.all(color: const Color(0xFFD32F2F), width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFD32F2F)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 14, color: Color(0xFFD32F2F)),
            ),
          ),
        ],
      ),
    );
  }

  /// Upload Guidelines widget showing PDF format and size requirements
  Widget _buildUploadGuidelines() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFF000000).withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Upload Guidelines',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF000000),
            ),
          ),
          const SizedBox(height: 12),
          _buildGuidelineItem(Icons.picture_as_pdf, 'PDF format only'),
          const SizedBox(height: 8),
          _buildGuidelineItem(Icons.file_present, 'Max 5MB file size'),
        ],
      ),
    );
  }

  /// Helper method to build individual guideline items
  Widget _buildGuidelineItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF000000).withOpacity(0.6)),
        const SizedBox(width: 10),
        Text(
          text,
          style: TextStyle(
            fontSize: 14,
            color: const Color(0xFF000000).withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  /// Build "Start Mock Interview" button
  Widget _buildMockInterviewButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const InterviewChatScreen(),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF000000),
          foregroundColor: const Color(0xFFFFFFFF),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 0,
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 24),
            SizedBox(width: 12),
            Text(
              'Start Mock Interview',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

/// AI Analysis button with dynamic loading messages and pulse animation
class _AIAnalysisButton extends ConsumerStatefulWidget {
  final String resumeText;

  const _AIAnalysisButton({required this.resumeText});

  @override
  ConsumerState<_AIAnalysisButton> createState() => _AIAnalysisButtonState();
}

class _AIAnalysisButtonState extends ConsumerState<_AIAnalysisButton>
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

  void _handleAnalysisPress() async {
    final analysisController = ref.read(analysisControllerProvider.notifier);

    // Trigger analysis
    await analysisController.analyzeResume(widget.resumeText);

    // Check if analysis was successful
    final analysisState = ref.read(analysisControllerProvider);
    if (analysisState is AsyncData && mounted) {
      // Auto-navigate to results screen on success
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) =>
              AnalysisResultScreen(resumeText: widget.resumeText),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final analysisState = ref.watch(analysisControllerProvider);
    final analysisController = ref.read(analysisControllerProvider.notifier);
    final isLoading = analysisState is AsyncLoading;
    final loadingMessage = analysisController.currentLoadingMessage;

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: isLoading ? null : _handleAnalysisPress,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF000000),
          foregroundColor: const Color(0xFFFFFFFF),
          disabledBackgroundColor: const Color(0xFF000000),
          disabledForegroundColor: const Color(0xFFFFFFFF),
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
                  Icon(Icons.psychology_outlined, size: 24),
                  SizedBox(width: 12),
                  Text(
                    'Analyze with AI',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
      ),
    );
  }
}
