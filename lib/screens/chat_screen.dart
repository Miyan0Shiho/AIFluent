// This file defines the chat screen of the AI chat application.
// It includes the chat interface with message display, input area, and thinking indicators.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ai_chat_app/providers/app_provider.dart';
import 'package:ai_chat_app/models/message.dart';
import 'package:ai_chat_app/widgets/message_widget.dart';
import 'package:ai_chat_app/widgets/thinking_indicator.dart';
import 'package:ai_chat_app/services/local_storage_service.dart';
import 'package:ai_chat_app/services/api_service.dart';

/// Chat screen for conversing with the AI
class ChatScreen extends StatefulWidget {
  const ChatScreen({Key? key}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isThinking = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Sends a message to the AI
  void _sendMessage() async {
    if (_textController.text.isEmpty) return;

    final appProvider = Provider.of<AppProvider>(context, listen: false);
    if (appProvider.currentSession == null) {
      await appProvider.createNewSession("New Conversation");
    }

    // Add user message to UI immediately
    final userMessage = Message(
      id: DateTime.now().toString(),
      content: _textController.text,
      role: 'user',
      timestamp: DateTime.now(),
    );

    // 更新会话中的消息列表
    appProvider.currentSession!.addMessage(userMessage);
    
    // 保存消息到本地存储
    await LocalStorageService.saveMessages([
      ...(await LocalStorageService.getMessages()),
      userMessage,
    ]);
    
    // 保存更新后的会话
    await LocalStorageService.saveChatSessions(appProvider.chatSessions);

    setState(() {
      _isThinking = true;
    });

    _textController.clear();

    // Scroll to bottom
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });

    try {
      // Send message to AI using the actual API
      final chatResponse = await ApiService.sendMessage(
        appProvider.currentSession!.id,
        userMessage.content,
        appProvider.authData!.user.id,
      );
      
      final aiMessage = chatResponse.message;
      
      // Add AI message to UI
      appProvider.currentSession!.messageIds.add(aiMessage.id);
      
      // 保存AI消息到本地存储
      await LocalStorageService.saveMessages([
        ...(await LocalStorageService.getMessages()),
        aiMessage,
      ]);
      
      // 更新会话时间戳
      appProvider.currentSession = appProvider.currentSession!.copyWith(
        updatedAt: DateTime.now(),
      );
      
      // 保存更新后的会话
      await LocalStorageService.saveChatSessions(appProvider.chatSessions);

      setState(() {
        _isThinking = false;
      });
    } catch (e) {
      setState(() {
        _isThinking = false;
      });
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error sending message: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    
    return Scaffold(
      backgroundColor: Color(0xFFfafcff),
      body: Column(
        children: [
          // Header
          if (MediaQuery.of(context).size.width <= 600)
            Container(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.menu),
                    onPressed: () {
                      // Open sidebar menu on mobile
                    },
                  ),
                  SizedBox(width: 16),
                  Text(
                    appProvider.currentSession?.title ?? 'New Chat',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          
          // Chat messages area
          Expanded(
            child: Container(
              padding: EdgeInsets.all(25),
              child: ListView.builder(
                controller: _scrollController,
                itemCount: appProvider.currentSession?.messageIds.length != null 
                    ? appProvider.currentSession!.messageIds.length + (_isThinking ? 1 : 0)
                    : _isThinking ? 1 : 0,
                itemBuilder: (context, index) {
                  // Show thinking indicator as the last item
                  if (_isThinking && index == (appProvider.currentSession?.messageIds.length ?? 0)) {
                    return ThinkingIndicator();
                  }
                  
                  // Show actual messages
                  final messageId = appProvider.currentSession!.messageIds[index];
                  // Retrieve the actual message object from local storage
                  return FutureBuilder<List<Message>>(
                    future: LocalStorageService.getMessages(),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        final message = snapshot.data!.firstWhere(
                          (msg) => msg.id == messageId,
                          orElse: () => Message(
                            id: messageId,
                            content: "Message not found",
                            role: 'user',
                            timestamp: DateTime.now(),
                          ),
                        );
                        return MessageWidget(message: message);
                      } else if (snapshot.hasError) {
                        return MessageWidget(
                          message: Message(
                            id: messageId,
                            content: "Error loading message",
                            role: 'user',
                            timestamp: DateTime.now(),
                          ),
                        );
                      }
                      // Show loading indicator while fetching messages
                      return Center(child: CircularProgressIndicator());
                    },
                  );
                },
              ),
            ),
          ),
          
          // Input area
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Color(0xFFf8faff),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            icon: Icon(Icons.add, color: Color(0xFF5d6cf7)),
                            onPressed: () {
                              // Add attachment functionality
                            },
                          ),
                          Expanded(
                            child: TextField(
                              controller: _textController,
                              decoration: InputDecoration(
                                hintText: 'Type a message...',
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(vertical: 12),
                              ),
                              onSubmitted: (_) => _sendMessage(),
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.send, color: Color(0xFF5d6cf7)),
                            onPressed: _sendMessage,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}