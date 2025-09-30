// This file defines the ChatSession model for the AI chat application.
// It includes classes for representing chat sessions and their metadata.

import 'package:ai_chat_app/models/message.dart';

/// Represents a chat session in the application
class ChatSession {
  final String id;
  final String title;
  final DateTime createdAt;
  DateTime updatedAt;
  final List<String> messageIds; // References to Message objects
  final bool isArchived;
  final String userId; // Reference to User object

  ChatSession({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.messageIds,
    required this.isArchived,
    required this.userId,
  });

  /// Creates a ChatSession instance from a JSON map
  factory ChatSession.fromJson(Map<String, dynamic> json) {
    return ChatSession(
      id: json['id'] as String,
      title: json['title'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      messageIds: List<String>.from(json['message_ids'] as List),
      isArchived: json['is_archived'] as bool,
      userId: json['user_id'] as String,
    );
  }

  /// Converts a ChatSession instance to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'message_ids': messageIds,
      'is_archived': isArchived,
      'user_id': userId,
    };
  }

  /// Creates a copy of the chat session with specified attributes replaced
  ChatSession copyWith({
    String? id,
    String? title,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? messageIds,
    bool? isArchived,
    String? userId,
  }) {
    return ChatSession(
      id: id ?? this.id,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      messageIds: messageIds ?? this.messageIds,
      isArchived: isArchived ?? this.isArchived,
      userId: userId ?? this.userId,
    );
  }

  /// Creates an empty chat session
  static ChatSession empty() {
    return ChatSession(
      id: '',
      title: '',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      messageIds: [],
      isArchived: false,
      userId: '',
    );
  }

  /// Adds a message to the chat session
  void addMessage(Message message) {
    // Add message ID to the messageIds list
    messageIds.add(message.id);
    // Update the updatedAt timestamp
    updatedAt = DateTime.now();
  }
}