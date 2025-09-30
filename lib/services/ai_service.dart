// 2025-1-15 23:12:41 [Trae] 创建AI服务
// 该文件实现了与本地部署的Qwen3模型的交互功能

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ai_chat_app/models/chat_message.dart';

class AIService {
  // 本地部署的Qwen3 API地址
  final String baseUrl = 'http://localhost:11434/api';
  
  // 模型名称
  final String modelName = 'qwen3:0.6b';

  // 发送消息到AI模型
  Future<String> sendMessage(String message, List<ChatMessage> history) async {
    try {
      // 构建对话历史
      List<Map<String, String>> messages = [];
      
      // 添加历史消息
      for (var msg in history) {
        messages.add({
          'role': msg.isUser ? 'user' : 'assistant',
          'content': msg.content,
        });
      }
      
      // 添加当前消息
      messages.add({
        'role': 'user',
        'content': message,
      });

      // 构建请求体
      final requestBody = {
        'model': modelName,
        'messages': messages,
        'stream': false,
      };

      // 发送POST请求
      final response = await http.post(
        Uri.parse('$baseUrl/chat'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      // 检查响应状态
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        return jsonResponse['message']['content'];
      } else {
        throw Exception('AI服务错误: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('发送消息失败: $e');
    }
  }

  // 检查AI服务是否可用
  Future<bool> isServiceAvailable() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/tags'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}