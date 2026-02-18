/// Exception thrown when a required configuration value is missing or invalid.
///
/// This typically indicates that the `.env` file is missing a required key.
/// See `.env.example` for the expected format.
class ConfigurationException implements Exception {
  final String message;

  const ConfigurationException(this.message);

  @override
  String toString() => 'ConfigurationException: $message';
}
