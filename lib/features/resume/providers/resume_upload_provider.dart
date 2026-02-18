import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/resume_upload_controller.dart';
import '../models/resume_upload_state.dart';

/// Provider for Resume Upload Controller
final resumeUploadControllerProvider =
    NotifierProvider<ResumeUploadController, ResumeUploadState>(
      ResumeUploadController.new,
    );
