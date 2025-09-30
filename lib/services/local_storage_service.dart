// This file defines the local storage service for persisting data on the device.
// It includes methods for storing and retrieving user data, chat sessions, messages, and settings.

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ai_chat_app/models/user.dart';
import 'package:ai_chat_app/models/chat_session.dart';
import 'package:ai_chat_app/models/message.dart';

/// Service for managing local storage using shared preferences
class LocalStorageService {
  static const String _authDataKey = 'auth_data';
  static const String _chatSessionsKey = 'chat_sessions';
  static const String _messagesKey = 'messages';
  static const String _currentSessionIdKey = 'current_session_id';
  static const String _settingsKey = 'settings';

  /// Saves authentication data to local storage
  static Future<void> saveAuthData(AuthData authData) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(authData.toJson());
    await prefs.setString(_authDataKey, jsonString);
  }

  /// Retrieves authentication data from local storage
  static Future<AuthData?> getAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_authDataKey);
    if (jsonString != null) {
      final jsonMap = jsonDecode(jsonString);
      return AuthData.fromJson(jsonMap);
    }
    return null;
  }

  /// Clears authentication data from local storage
  static Future<void> clearAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_authDataKey);
  }

  /// Saves chat sessions to local storage
  static Future<void> saveChatSessions(List<ChatSession> sessions) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(sessions.map((s) => s.toJson()).toList());
    await prefs.setString(_chatSessionsKey, jsonString);
  }

  /// Retrieves chat sessions from local storage
  static Future<List<ChatSession>> getChatSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_chatSessionsKey);
    if (jsonString != null) {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((s) => ChatSession.fromJson(s)).toList();
    }
    return [];
  }

  /// Saves the current session ID to local storage
  static Future<void> saveCurrentSessionId(String sessionId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentSessionIdKey, sessionId);
  }

  /// Retrieves the current session ID from local storage
  static Future<String?> getCurrentSessionId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentSessionIdKey);
  }

  /// Saves user settings to local storage
  static Future<void> saveSettings(Map<String, dynamic> settings) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(settings);
    await prefs.setString(_settingsKey, jsonString);
  }

  /// Saves messages to local storage
  static Future<void> saveMessages(List<Message> messages) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(messages.map((m) => m.toJson()).toList());
    await prefs.setString(_messagesKey, jsonString);
  }

  /// Retrieves messages from local storage
  static Future<List<Message>> getMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_messagesKey);
    if (jsonString != null) {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((m) => Message.fromJson(m)).toList();
    }
    return [];
  }

  /// Retrieves user settings from local storage
  static Future<Map<String, dynamic>> getSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_settingsKey);
    if (jsonString != null) {
      return jsonDecode(jsonString);
    }
    return {};
  }
}