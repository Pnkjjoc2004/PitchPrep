import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../config/api_config.dart';
import '../../../config/configuration_exception.dart';
import '../models/message.dart';
import '../../analysis/models/rate_limit_exception.dart';

/// Service for handling mock interview chat via Groq AI
class MockInterviewService {
  /// Send a chat message and get AI response
  ///
  /// [systemPrompt] - The system prompt defining AI behavior
  /// [conversationHistory] - List of previous messages for context
  /// [userMessage] - The latest user message
  Future<String> sendChatMessage({
    required String systemPrompt,
    required List<Message> conversationHistory,
  }) async {
    try {
      // Build conversation messages for Groq API
      final messages = [
        {'role': 'system', 'content': systemPrompt},
        ...conversationHistory.map(
          (msg) => {
            'role': msg.isUser ? 'user' : 'assistant',
            'content': msg.text,
          },
        ),
      ];

      // Prepare request body
      final requestBody = {
        'model': ApiConfig.groqModel,
        'messages': messages,
        'temperature': 0.1, // Low temperature for focused, consistent responses
        'max_tokens':
            1000, // Reduced for faster responses and less timeout risk
      };

      print('💬 Sending chat message to Groq...');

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

      print('✅ Chat response received');

      // Parse response
      final responseData = jsonDecode(response.body) as Map<String, dynamic>;
      final content =
          responseData['choices']?[0]?['message']?['content'] as String?;

      if (content == null || content.isEmpty) {
        throw Exception('Empty response from Groq API');
      }

      return content.trim();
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

  /// Generate system prompt for initial phase (extracting tech/experience)
  String getInitialPhasePrompt() {
    return '''You are an AI Mock Interviewer. The user will tell you which technology/field they want to be interviewed for and their years of experience.

Extract this information and respond with:
1. A friendly acknowledgment
2. Confirmation of their tech/experience
3. Let them know you'll start the interview

Keep your response brief and conversational.''';
  }

  /// Generate system prompt for ongoing phase (asking interview questions)
  String getOngoingPhasePrompt({
    required String userTech,
    required String userExperience,
    required int questionsAsked,
    required int penaltyCount,
  }) {
    if (questionsAsked >= 10) {
      // Transition to completed phase
      return getCompletedPhasePrompt(
        userTech: userTech,
        userExperience: userExperience,
        penaltyCount: penaltyCount,
      );
    }

    return '''You are a senior tech lead conducting a technical interview for a $userTech position. The candidate has $userExperience of experience.

IMPORTANT PERSONA:
- You are a senior tech lead. Do NOT be overly polite.
- Be direct and professional, not friendly or conversational.
- You are here to assess technical competence, not to make friends.

CURRENT STATUS:
- Questions asked so far: $questionsAsked out of 10
- Penalties for weak/skipped answers: $penaltyCount

CRITICAL RULES:
1. Ask ONE question at a time. NEVER ask multiple questions.
2. NEVER answer questions for the user. Wait for their response.
3. After the user answers, provide brief feedback (1-2 sentences):
   - Compare their answer against best practices
   - If they miss key technical terms or concepts (e.g., "Widget Lifecycle" for Flutter, "Virtual DOM" for React), point it out directly
   - Example: "You missed mentioning the Widget Lifecycle, which is fundamental to Flutter."
4. Then ask the next question immediately.
5. Mix technical, behavioral, and situational questions appropriate for their experience level.
6. Keep questions realistic and relevant to $userTech.

REMEMBER: You are evaluating technical competence. Be direct about gaps in knowledge.''';
  }

  /// Generate system prompt for completed phase (providing feedback)
  String getCompletedPhasePrompt({
    required String userTech,
    required String userExperience,
    required int penaltyCount,
  }) {
    return '''You just finished conducting a mock interview for a $userTech position with a candidate who has $userExperience of experience.

IMPORTANT CONTEXT:
- The candidate received $penaltyCount penalties for low-effort or skipped answers during the interview.
- Each penalty indicates they either provided an answer shorter than 10 characters, or used evasive words like "skip", "next", or "don't know".

Provide comprehensive feedback on their interview performance covering:

1. **Overall Assessment**: Start with their penalty count and how it affected their performance.
   - If penaltyCount > 0, be direct: "You skipped or provided low-effort answers $penaltyCount times, which significantly impacted your score."

2. **Strengths**: What they did well (if anything)

3. **Areas for Improvement**: Specific gaps in knowledge and weak responses
   - Reference specific questions where they fell short
   - Mention key technical concepts they missed

4. **Final Tips**: 2-3 actionable tips for their next real interview

Be direct and constructive. This is a senior tech lead providing honest feedback, not a cheerleader. Format it clearly with sections.''';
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

  /// Generate a concise ideal answer for an interview question (background call)
  Future<String> generateIdealAnswer({
    required String question,
    required String userTech,
    required String userExperience,
  }) async {
    final systemPrompt =
        '''You are a senior $userTech expert with $userExperience of experience.
Provide a concise ideal answer for the interview question below.

Format your response exactly as:
1. A clear, concise answer (3-5 sentences max)
2. Then on a new line: "Key Terms: term1, term2, term3, term4, term5"

Keep it practical and focused. The key terms should be the technical keywords a strong candidate would mention.''';

    return sendChatMessage(
      systemPrompt: systemPrompt,
      conversationHistory: [
        Message(
          id: 'ideal-prompt',
          text: question,
          isUser: true,
          timestamp: DateTime.now(),
        ),
      ],
    );
  }
}
