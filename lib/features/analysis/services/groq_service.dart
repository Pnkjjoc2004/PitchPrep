import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../config/api_config.dart';
import '../../../config/configuration_exception.dart';
import '../models/resume_analysis.dart';
import '../models/rate_limit_exception.dart';

/// Service for interacting with Groq AI API
class GroqService {
  /// System prompt instructing the AI to act as an ATS expert
  static const String _systemPrompt = '''
You are an expert ATS (Applicant Tracking System) analyzer and career consultant. 
Analyze the provided resume text and return ONLY a valid JSON object with this exact structure:

{
  "mainRole": "<primary job title/role, e.g., 'Senior Flutter Developer'>",
  "atsScore": <integer 0-100>,
  "strengths": [<list of 3-5 key strengths as strings>],
  "missingSkills": [<list of 3-5 missing or weak areas as strings>],
  "impactSuggestions": [
    {
      "title": "<suggestion title>",
      "description": "<detailed description>",
      "example": "<concrete example>"
    }
  ],
  "optimizationTips": [<list of 3-5 actionable tips as strings>]
}

Be specific, actionable, and constructive. Focus on:
- Keyword optimization for ATS systems
- Quantifiable achievements
- Proper formatting and structure
- Industry-standard terminology
- Clear value propositions

Return ONLY the JSON object, no additional text or explanation.
''';

  /// Analyze resume text using Groq AI API
  Future<ResumeAnalysis> analyzeResume(String resumeText) async {
    try {
      // Prepare request body
      final requestBody = {
        'model': ApiConfig.groqModel,
        'messages': [
          {'role': 'system', 'content': _systemPrompt},
          {'role': 'user', 'content': 'Resume text to analyze:\n\n$resumeText'},
        ],
        'temperature': ApiConfig.temperature,
        'max_tokens': ApiConfig.maxTokens,
        'response_format': {'type': 'json_object'},
      };

      print('🚀 Making Groq API request...');

      // Make HTTP POST request
      final response = await http
          .post(
            Uri.parse(ApiConfig.groqChatCompletionsUrl),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${ApiConfig.groqApiKey}',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(Duration(seconds: ApiConfig.requestTimeoutSeconds));

      // Log rate limit information from response headers
      _logRateLimitInfo(response);

      // Handle rate limit errors (429)
      if (response.statusCode == 429) {
        final retryAfter = _getRetryAfterSeconds(response);
        print('⚠️ Rate limit exceeded! Retry after: $retryAfter seconds');

        throw RateLimitException(
          message:
              'Rate limit reached. Please try again in $retryAfter seconds.',
          retryAfterSeconds: retryAfter,
        );
      }

      // Check response status
      if (response.statusCode != 200) {
        final errorBody = jsonDecode(response.body);
        throw Exception(
          'Groq API error (${response.statusCode}): ${errorBody['error']?['message'] ?? 'Unknown error'}',
        );
      }

      print('✅ Groq API request successful');

      // Parse response
      final responseData = jsonDecode(response.body) as Map<String, dynamic>;
      final content =
          responseData['choices']?[0]?['message']?['content'] as String?;

      if (content == null || content.isEmpty) {
        throw Exception('Empty response from Groq API');
      }

      // Parse JSON content
      final analysisJson = jsonDecode(content) as Map<String, dynamic>;

      // Convert to ResumeAnalysis model
      return ResumeAnalysis.fromJson(analysisJson);
    } on ConfigurationException {
      rethrow;
    } on RateLimitException {
      // Re-throw rate limit exceptions as-is
      rethrow;
    } on http.ClientException catch (e) {
      throw Exception('Network error: ${e.message}');
    } on FormatException catch (e) {
      throw Exception('Invalid JSON response: ${e.message}');
    } catch (e) {
      rethrow;
    }
  }

  /// Log rate limit information from response headers
  void _logRateLimitInfo(http.Response response) {
    final remainingTokens = response.headers['x-ratelimit-remaining-tokens'];
    final limitTokens = response.headers['x-ratelimit-limit-tokens'];
    final remainingRequests =
        response.headers['x-ratelimit-remaining-requests'];
    final limitRequests = response.headers['x-ratelimit-limit-requests'];

    print('📊 Rate Limit Info:');
    if (remainingTokens != null && limitTokens != null) {
      print('   Tokens: $remainingTokens / $limitTokens remaining');
    }
    if (remainingRequests != null && limitRequests != null) {
      print('   Requests: $remainingRequests / $limitRequests remaining');
    }
  }

  /// Extract retry-after duration from response
  int _getRetryAfterSeconds(http.Response response) {
    // Check for Retry-After header (standard HTTP header)
    final retryAfterHeader = response.headers['retry-after'];
    if (retryAfterHeader != null) {
      final seconds = int.tryParse(retryAfterHeader);
      if (seconds != null) return seconds;
    }

    // Check for x-ratelimit-reset-requests header (timestamp)
    final resetHeader = response.headers['x-ratelimit-reset-requests'];
    if (resetHeader != null) {
      try {
        final resetTime = DateTime.parse(resetHeader);
        final now = DateTime.now();
        final difference = resetTime.difference(now).inSeconds;
        if (difference > 0) return difference;
      } catch (_) {}
    }

    // Default to 60 seconds if no header found
    return 60;
  }
}
