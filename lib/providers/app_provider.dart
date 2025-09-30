// This file defines the application state provider using the Provider package.
// It manages user authentication, chat sessions, and application settings.

import 'package:flutter/foundation.dart';
import 'package:ai_chat_app/models/user.dart';
import 'package:ai_chat_app/services/api_service.dart';
import 'package:ai_chat_app/services/local_storage_service.dart';
import 'package:ai_chat_app/models/chat_session.dart';

/// Application state provider
class AppProvider extends ChangeNotifier {
  AuthData? _authData;
  List<ChatSession> _chatSessions = [];
  ChatSession? _currentSession;
  Map<String, dynamic> _settings = {};
  bool _isLoading = false;
  String _errorMessage = '';

  // Getters
  AuthData? get authData => _authData;
  List<ChatSession> get chatSessions => _chatSessions;
  ChatSession? get currentSession => _currentSession;
  Map<String, dynamic> get settings => _settings;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  bool get isAuthenticated => _authData != null && _authData!.expiry.isAfter(DateTime.now());

  // Setters
  set currentSession(ChatSession? session) {
    _currentSession = session;
    notifyListeners();
  }

  /// Initializes the application provider
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Load saved authentication data
      _authData = await LocalStorageService.getAuthData();
      
      // Load saved settings
      _settings = await LocalStorageService.getSettings();
      
      // Load chat sessions if authenticated
      if (_authData != null) {
        _chatSessions = await LocalStorageService.getChatSessions();
        final currentSessionId = await LocalStorageService.getCurrentSessionId();
        _currentSession = _chatSessions.firstWhere(
          (session) => session.id == currentSessionId,
          orElse: () => _chatSessions.isNotEmpty ? _chatSessions.first : ChatSession(
            id: '',
            userId: '',
            title: '',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
            messageIds: [],
            isArchived: false,
          ),
        );
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Logs in the user
  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final authResponse = await ApiService.authenticate(username, password);
      // 后端API直接返回用户信息，而不是嵌套在'user'字段中
      _authData = AuthData.fromJson({
        'user': authResponse,  // 直接使用整个响应作为用户数据
        'token': authResponse['token'],
        'expiry': DateTime.now().add(Duration(hours: 24)).toIso8601String(), // 24小时过期
      });
      await LocalStorageService.saveAuthData(_authData!);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Registers a new user
  Future<bool> register(String username, String email, String password) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final authResponse = await ApiService.register(username, email, password);
      // After registration, automatically log in the user
      // 后端API直接返回用户信息，而不是嵌套在'user'字段中
      _authData = AuthData.fromJson({
        'user': authResponse,  // 直接使用整个响应作为用户数据
        'token': authResponse['token'],
        'expiry': DateTime.now().add(Duration(hours: 24)).toIso8601String(), // 24小时过期
      });
      await LocalStorageService.saveAuthData(_authData!);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Logs out the user
  Future<void> logout() async {
    _authData = null;
    _chatSessions = [];
    _currentSession = null;
    await LocalStorageService.clearAuthData();
    notifyListeners();
  }

  /// Creates a new chat session
  Future<void> createNewSession(String title) async {
    if (_authData == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final newSession = await ApiService.createSession(
        title,
        _authData!.user.id,
      );
      _chatSessions.add(newSession);
      _currentSession = newSession;
      await LocalStorageService.saveCurrentSessionId(newSession.id);
      await LocalStorageService.saveChatSessions(_chatSessions);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Loads all chat sessions for the user
  Future<void> loadChatSessions() async {
    if (_authData == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      _chatSessions = await ApiService.getSessions(_authData!.user.id);
      await LocalStorageService.saveChatSessions(_chatSessions);
      
      // Set current session if not set
      if (_currentSession == null && _chatSessions.isNotEmpty) {
        _currentSession = _chatSessions.first;
        await LocalStorageService.saveCurrentSessionId(_currentSession!.id);
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Updates user profile
  Future<bool> updateUserProfile(User updatedUser) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final user = await ApiService.updateUserProfile(updatedUser);
      if (_authData != null) {
        _authData = _authData!.copyWith(user: user);
        await LocalStorageService.saveAuthData(_authData!);
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Updates application settings
  Future<void> updateSettings(Map<String, dynamic> newSettings) async {
    _settings = {..._settings, ...newSettings};
    await LocalStorageService.saveSettings(_settings);
    notifyListeners();
  }
}