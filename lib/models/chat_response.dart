// 2025-1-15 23:12:41 [Trae] 创建聊天响应模型
// 该文件定义了聊天API响应的数据结构

import 'message.dart';

class ChatResponse {
  final Message message;

  ChatResponse({
    required this.message,
  });

  /// Creates a ChatResponse instance from a JSON map
  factory ChatResponse.fromJson(Map<String, dynamic> json) {
    return ChatResponse(
      message: Message.fromJson(json['message'] as Map<String, dynamic>),
    );
  }

  /// Converts a ChatResponse instance to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'message': message.toJson(),
    };
  }
}