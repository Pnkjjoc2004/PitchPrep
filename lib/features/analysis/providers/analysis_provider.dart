import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/analysis_controller.dart';
import '../models/resume_analysis.dart';

/// Provider for Resume Analysis Controller
final analysisControllerProvider =
    AsyncNotifierProvider<AnalysisController, ResumeAnalysis>(
      AnalysisController.new,
    );
