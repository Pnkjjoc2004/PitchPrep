/// Custom exception for API rate limits
class RateLimitException implements Exception {
  final String message;
  final int? retryAfterSeconds;

  RateLimitException({required this.message, this.retryAfterSeconds});

  @override
  String toString() => message;
}
