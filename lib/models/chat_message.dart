// 2025-1-15 23:12:41 [Trae] 创建聊天消息模型
// 该文件定义了聊天消息的数据结构，包括发送者、内容、时间等信息

class ChatMessage {
  final String id;
  final String sender;
  final String content;
  final DateTime timestamp;
  final bool isUser;
  final bool hasThinkingArea;
  final String? thinkingContent;
  final List<InsightItem>? insights;

  ChatMessage({
    required this.id,
    required this.sender,
    required this.content,
    required this.timestamp,
    required this.isUser,
    this.hasThinkingArea = false,
    this.thinkingContent,
    this.insights,
  });

  // 从JSON创建ChatMessage对象
  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'],
      sender: json['sender'],
      content: json['content'],
      timestamp: DateTime.parse(json['timestamp']),
      isUser: json['isUser'],
      hasThinkingArea: json['hasThinkingArea'] ?? false,
      thinkingContent: json['thinkingContent'],
      insights: json['insights'] != null
          ? (json['insights'] as List)
              .map((e) => InsightItem.fromJson(e))
              .toList()
          : null,
    );
  }

  // 将ChatMessage对象转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender': sender,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'isUser': isUser,
      'hasThinkingArea': hasThinkingArea,
      'thinkingContent': thinkingContent,
      'insights': insights?.map((e) => e.toJson()).toList(),
    };
  }
}

// 洞察项模型
class InsightItem {
  final String title;
  final String content;
  final bool isExpanded;

  InsightItem({
    required this.title,
    required this.content,
    this.isExpanded = false,
  });

  // 从JSON创建InsightItem对象
  factory InsightItem.fromJson(Map<String, dynamic> json) {
    return InsightItem(
      title: json['title'],
      content: json['content'],
      isExpanded: json['isExpanded'] ?? false,
    );
  }

  // 将InsightItem对象转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'content': content,
      'isExpanded': isExpanded,
    };
  }
}