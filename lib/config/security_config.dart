import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'configuration_exception.dart';

/// Centralized access point for all sensitive configuration values.
///
/// Keys are loaded from the `.env` file at app startup via `dotenv.load()`.
/// If a required key is missing or empty, a [ConfigurationException] is thrown
/// with instructions to check the `.env` file.
class SecurityConfig {
  SecurityConfig._(); // Prevent instantiation

  /// Groq API key for AI services.
  ///
  /// Throws [ConfigurationException] if the key is not set.
  static String get groqKey {
    final key = dotenv.env['GROQ_API_KEY'] ?? '';
    if (key.isEmpty) {
      throw ConfigurationException(
        'GROQ_API_KEY is missing or empty. '
        'Please add it to your .env file in the project root.\n'
        'See .env.example for the required format.',
      );
    }
    return key;
  }
}
