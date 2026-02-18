import 'security_config.dart';

/// API Configuration for external services
class ApiConfig {
  // Groq API Key — loaded from .env via SecurityConfig
  static String get groqApiKey => SecurityConfig.groqKey;

  // Groq API Configuration
  static const String groqBaseUrl = 'https://api.groq.com/openai/v1';
  static const String groqChatCompletionsEndpoint = '/chat/completions';
  static const String groqModel = 'llama-3.3-70b-versatile';

  // Request Configuration
  static const int requestTimeoutSeconds = 60;
  static const double temperature = 0.7;
  static const int maxTokens = 3000;

  // Full endpoint URL
  static String get groqChatCompletionsUrl =>
      '$groqBaseUrl$groqChatCompletionsEndpoint';
}
