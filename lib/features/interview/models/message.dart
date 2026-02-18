import 'package:flutter/foundation.dart';

/// Represents a single chat message in the mock interview
@immutable
class Message {
  /// Unique identifier for the message
  final String id;

  /// Message content/text
  final String text;

  /// Whether this message is from the user (true) or AI (false)
  final bool isUser;

  /// Timestamp when the message was created
  final DateTime timestamp;

  /// Whether this message triggered a penalty (low-effort/skip)
  final bool isPenalized;

  /// Optional ideal answer for AI question messages (hidden until revealed)
  final String? idealAnswer;

  const Message({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isPenalized = false,
    this.idealAnswer,
  });

  /// Factory constructor to create Message from JSON
  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as String,
      text: json['text'] as String,
      isUser: json['isUser'] as bool,
      timestamp: DateTime.parse(json['timestamp'] as String),
      isPenalized: json['isPenalized'] as bool? ?? false,
      idealAnswer: json['idealAnswer'] as String?,
    );
  }

  /// Convert Message to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'isUser': isUser,
      'timestamp': timestamp.toIso8601String(),
      'isPenalized': isPenalized,
      'idealAnswer': idealAnswer,
    };
  }

  /// Create a copy of this message with updated fields
  Message copyWith({
    String? id,
    String? text,
    bool? isUser,
    DateTime? timestamp,
    bool? isPenalized,
    String? idealAnswer,
  }) {
    return Message(
      id: id ?? this.id,
      text: text ?? this.text,
      isUser: isUser ?? this.isUser,
      timestamp: timestamp ?? this.timestamp,
      isPenalized: isPenalized ?? this.isPenalized,
      idealAnswer: idealAnswer ?? this.idealAnswer,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Message &&
        other.id == id &&
        other.text == text &&
        other.isUser == isUser &&
        other.timestamp == timestamp &&
        other.isPenalized == isPenalized &&
        other.idealAnswer == idealAnswer;
  }

  @override
  int get hashCode {
    return Object.hash(id, text, isUser, timestamp, isPenalized, idealAnswer);
  }

  @override
  String toString() {
    return 'Message(id: $id, text: $text, isUser: $isUser, timestamp: $timestamp, isPenalized: $isPenalized, idealAnswer: ${idealAnswer != null ? "..." : "null"})';
  }
}
