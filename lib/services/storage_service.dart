// 2025-1-15 23:12:41 [Trae] 创建本地存储服务
// 该文件实现了聊天记录和用户设置的本地存储功能

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ai_chat_app/models/chat_session.dart';
import 'package:ai_chat_app/models/user.dart';

class StorageService {
  static const String _sessionsKey = 'chat_sessions';
  static const String _currentUserKey = 'current_user';
  static const String _currentSessionIdKey = 'current_session_id';

  // 保存聊天会话
  Future<void> saveSessions(List<ChatSession> sessions) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sessionsJson = sessions.map((s) => s.toJson()).toList();
      await prefs.setString(_sessionsKey, jsonEncode(sessionsJson));
    } catch (e) {
      throw Exception('保存会话失败: $e');
    }
  }

  // 获取聊天会话
  Future<List<ChatSession>> getSessions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sessionsJson = prefs.getString(_sessionsKey);
      
      if (sessionsJson != null) {
        final sessionsList = jsonDecode(sessionsJson) as List;
        return sessionsList.map((s) => ChatSession.fromJson(s)).toList();
      }
      
      return [];
    } catch (e) {
      throw Exception('获取会话失败: $e');
    }
  }

  // 保存当前用户
  Future<void> saveCurrentUser(User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_currentUserKey, jsonEncode(user.toJson()));
    } catch (e) {
      throw Exception('保存用户信息失败: $e');
    }
  }

  // 获取当前用户
  Future<User?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_currentUserKey);
      
      if (userJson != null) {
        return User.fromJson(jsonDecode(userJson));
      }
      
      return null;
    } catch (e) {
      throw Exception('获取用户信息失败: $e');
    }
  }

  // 保存当前会话ID
  Future<void> saveCurrentSessionId(String sessionId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_currentSessionIdKey, sessionId);
    } catch (e) {
      throw Exception('保存会话ID失败: $e');
    }
  }

  // 获取当前会话ID
  Future<String?> getCurrentSessionId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_currentSessionIdKey);
    } catch (e) {
      throw Exception('获取会话ID失败: $e');
    }
  }

  // 清除所有数据
  Future<void> clearAllData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    } catch (e) {
      throw Exception('清除数据失败: $e');
    }
  }
}