import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../config/api_config.dart';
import '../../../config/configuration_exception.dart';
import '../models/interview_questions_response.dart';
import '../../analysis/models/rate_limit_exception.dart';

/// Service for generating interview questions via Groq AI
class InterviewQuestionService {
  /// System prompt for interview question generation
  static const String _systemPrompt = '''
You are an expert technical interviewer for top tech companies (Google, Meta, Amazon, Microsoft, and innovative startups). You have 15+ years of experience conducting technical and behavioral interviews.

Analyze the following resume text and generate personalized interview questions that would realistically be asked for this candidate's background.

Generate EXACTLY 5-7 interview questions following this distribution:
- 3 TECHNICAL questions (coding, algorithms, system design, framework-specific)
- 2 BEHAVIORAL questions (teamwork, problem-solving, conflict, leadership)
- 1-2 PROJECT DEEP-DIVE questions (specific to resume projects/achievements)

For each question, provide:
1. The exact question an interviewer would ask
2. What the interviewer is actually testing (intent)
3. A STAR method hint to help structure the answer

Return ONLY a valid JSON object in this format:
{
  "main_role": "<identified primary role, e.g., 'Senior Flutter Developer'>",
  "questions": [
    {
      "type": "Technical|Behavioral|Project Deep-Dive",
      "question": "<realistic interview question>",
      "intent": "<what the interviewer wants to assess>",
      "star_hint": "<specific STAR guidance for this question>"
    }
  ]
}

Make questions realistic, role-appropriate, and tailored to their experience level.
''';

  /// Generate interview questions based on resume text and main skill
  Future<InterviewQuestionsResponse> generateQuestions({
    required String resumeText,
    required String mainSkill,
  }) async {
    try {
      // Prepare request body
      final requestBody = {
        'model': ApiConfig.groqModel,
        'messages': [
          {'role': 'system', 'content': _systemPrompt},
          {
            'role': 'user',
            'content':
                'RESUME TEXT:\n$resumeText\n\nPRIMARY SKILL/ROLE: $mainSkill',
          },
        ],
        'temperature': 0.8, // Slightly higher for creative questions
        'max_tokens': ApiConfig.maxTokens,
        'response_format': {'type': 'json_object'},
      };

      print('🎯 Generating interview questions...');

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

      // Log rate limit information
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

      print('✅ Interview questions generated successfully');

      // Parse response
      final responseData = jsonDecode(response.body) as Map<String, dynamic>;
      final content =
          responseData['choices']?[0]?['message']?['content'] as String?;

      if (content == null || content.isEmpty) {
        throw Exception('Empty response from Groq API');
      }

      // Parse JSON content
      final questionsJson = jsonDecode(content) as Map<String, dynamic>;

      // Convert to InterviewQuestionsResponse model
      return InterviewQuestionsResponse.fromJson(questionsJson);
    } on ConfigurationException {
      rethrow;
    } on RateLimitException {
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
    // Check for Retry-After header
    final retryAfterHeader = response.headers['retry-after'];
    if (retryAfterHeader != null) {
      final seconds = int.tryParse(retryAfterHeader);
      if (seconds != null) return seconds;
    }

    // Check for x-ratelimit-reset-requests header
    final resetHeader = response.headers['x-ratelimit-reset-requests'];
    if (resetHeader != null) {
      try {
        final resetTime = DateTime.parse(resetHeader);
        final now = DateTime.now();
        final difference = resetTime.difference(now).inSeconds;
        if (difference > 0) return difference;
      } catch (_) {}
    }

    // Default to 60 seconds
    return 60;
  }
}
