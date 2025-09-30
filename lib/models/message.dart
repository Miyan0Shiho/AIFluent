// This file defines the Message model for the AI chat application.
// It includes classes for representing chat messages, including regular messages and thinking messages.

/// Represents a chat message in the application
class Message {
  final String id;
  final String content;
  final String role; // 'user' or 'assistant'
  final DateTime timestamp;
  final List<Insight>? insights;
  final bool isThinking;

  Message({
    required this.id,
    required this.content,
    required this.role,
    required this.timestamp,
    this.insights,
    this.isThinking = false,
  });

  /// Creates a Message instance from a JSON map
  factory Message.fromJson(Map<String, dynamic> json) {
    List<Insight>? insights;
    if (json['insights'] != null) {
      insights = (json['insights'] as List)
          .map((e) => Insight.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return Message(
      id: json['id'] as String,
      content: json['content'] as String,
      role: json['role'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      insights: insights,
      isThinking: json['is_thinking'] as bool? ?? false,
    );
  }

  /// Converts a Message instance to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'role': role,
      'timestamp': timestamp.toIso8601String(),
      'insights': insights?.map((e) => e.toJson()).toList(),
      'is_thinking': isThinking,
    };
  }

  /// Creates a copy of the message with specified attributes replaced
  Message copyWith({
    String? id,
    String? content,
    String? role,
    DateTime? timestamp,
    List<Insight>? insights,
    bool? isThinking,
  }) {
    return Message(
      id: id ?? this.id,
      content: content ?? this.content,
      role: role ?? this.role,
      timestamp: timestamp ?? this.timestamp,
      insights: insights ?? this.insights,
      isThinking: isThinking ?? this.isThinking,
    );
  }
}

/// Represents an insight card within a message
class Insight {
  final String title;
  final String content;
  bool isExpanded;

  Insight({
    required this.title,
    required this.content,
    this.isExpanded = false,
  });

  /// Creates an Insight instance from a JSON map
  factory Insight.fromJson(Map<String, dynamic> json) {
    return Insight(
      title: json['title'] as String,
      content: json['content'] as String,
      isExpanded: json['is_expanded'] as bool? ?? false,
    );
  }

  /// Converts an Insight instance to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'content': content,
      'is_expanded': isExpanded,
    };
  }

  /// Creates a copy of the insight with specified attributes replaced
  Insight copyWith({
    String? title,
    String? content,
    bool? isExpanded,
  }) {
    return Insight(
      title: title ?? this.title,
      content: content ?? this.content,
      isExpanded: isExpanded ?? this.isExpanded,
    );
  }
}

/// Represents a chat conversation
class Chat {
  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<Message> messages;

  Chat({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.messages,
  });

  /// Creates a Chat instance from a JSON map
  factory Chat.fromJson(Map<String, dynamic> json) {
    return Chat(
      id: json['id'] as String,
      title: json['title'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      messages: (json['messages'] as List)
          .map((e) => Message.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Converts a Chat instance to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'messages': messages.map((e) => e.toJson()).toList(),
    };
  }

  /// Creates a copy of the chat with specified attributes replaced
  Chat copyWith({
    String? id,
    String? title,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<Message>? messages,
  }) {
    return Chat(
      id: id ?? this.id,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      messages: messages ?? this.messages,
    );
  }
}