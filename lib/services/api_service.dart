// This file defines the API service for communicating with the Python backend.
// It includes methods for sending messages to the AI model and managing chat sessions.

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ai_chat_app/models/chat_response.dart';
import 'package:ai_chat_app/models/chat_session.dart';
import 'package:ai_chat_app/models/user.dart';

/// Service for communicating with the Python backend API
class ApiService {
  static const String _baseUrl = 'http://localhost:8000'; // Default base URL for local development
  static const String _apiKey = 'your-api-key-here'; // Replace with actual API key management

  /// Sends a message to the chat API
  static Future<ChatResponse> sendMessage(String sessionId, String content, String userId) async {
    try {
      final url = Uri.parse('$_baseUrl/api/chat');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'session_id': sessionId,
          'content': content,
          'user_id': userId,
        }),
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        return ChatResponse.fromJson(jsonResponse);
      } else {
        throw Exception('Failed to send message: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error sending message: $e');
    }
  }

  /// Creates a new chat session
  static Future<ChatSession> createSession(String title, String userId) async {
    try {
      final url = Uri.parse('$_baseUrl/api/sessions');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'title': title,
          'user_id': userId,
        }),
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        return ChatSession.fromJson(jsonResponse['session']);
      } else {
        throw Exception('Failed to create session: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error creating session: $e');
    }
  }

  /// Gets all chat sessions for a user
  static Future<List<ChatSession>> getSessions(String userId) async {
    try {
      final url = Uri.parse('$_baseUrl/api/sessions?user_id=$userId');
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $_apiKey',
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        final List sessions = jsonResponse['sessions'];
        return sessions.map((s) => ChatSession.fromJson(s)).toList();
      } else {
        throw Exception('Failed to get sessions: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting sessions: $e');
    }
  }

  /// Authenticates a user
  static Future<Map<String, dynamic>> authenticate(String username, String password) async {
    try {
      final url = Uri.parse('$_baseUrl/api/auth/login');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        return jsonResponse;
      } else {
        throw Exception('Failed to authenticate: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error authenticating: $e');
    }
  }

  /// Registers a new user
  static Future<Map<String, dynamic>> register(String username, String email, String password) async {
    try {
      final url = Uri.parse('$_baseUrl/api/auth/register');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        return jsonResponse;
      } else {
        throw Exception('Failed to register: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error registering: $e');
    }
  }

  /// Updates user profile
  static Future<User> updateUserProfile(User user) async {
    try {
      final url = Uri.parse('$_baseUrl/api/users/${user.id}');
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode(user.toJson()),
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        return User.fromJson(jsonResponse['user']);
      } else {
        throw Exception('Failed to update user profile: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating user profile: $e');
    }
  }
}