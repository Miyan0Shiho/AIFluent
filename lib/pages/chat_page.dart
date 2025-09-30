// 2025-1-15 23:12:41 [Trae] 创建聊天页面
// 该文件实现了聊天主界面，包括消息列表和输入框

import 'package:flutter/material.dart';
import '../../models/chat_message.dart';
import '../../models/chat_session.dart';
import '../../models/message.dart';
import '../../services/api_service.dart';
import '../../services/storage_service.dart';
import '../../widgets/chat_message_widget.dart';
import '../../widgets/chat_input.dart';

class ChatPage extends StatefulWidget {
  final VoidCallback onNewChat;
  final bool isDesktop;

  const ChatPage({
    Key? key,
    required this.onNewChat,
    this.isDesktop = false,
  }) : super(key: key);

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final StorageService _storageService = StorageService();
  
  List<ChatMessage> _messages = [];
  bool _isSending = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadCurrentSession();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentSession() async {
    try {
      final currentSessionId = await _storageService.getCurrentSessionId();
      
      if (currentSessionId != null) {
        // 根据messageIds从存储中加载实际的消息内容
        // 这里简化处理，实际应该从存储服务中获取消息
        setState(() {
          // 加载当前会话的消息
          _messages = []; // 暂时置空，实际应根据messageIds加载消息
        });
      } else {
        // 创建新会话
        final newSessionId = DateTime.now().millisecondsSinceEpoch.toString();
        await _storageService.saveCurrentSessionId(newSessionId);
      }
    } catch (e) {
      if (mounted) {
        // 在生产环境中避免使用print，可以考虑使用日志服务
        debugPrint('加载会话失败: $e');
      }
    }
  }

  Future<void> _saveSession() async {
    try {
      final sessionId = await _storageService.getCurrentSessionId();
      if (sessionId == null) return;
      
      final sessions = await _storageService.getSessions();
      final now = DateTime.now();
      
      // 查找或创建当前会话
      ChatSession? currentSession;
      for (int i = 0; i < sessions.length; i++) {
        if (sessions[i].id == sessionId) {
          currentSession = sessions[i];
          break;
        }
      }
      
      if (currentSession == null) {
        currentSession = ChatSession(
          id: sessionId,
          title: _messages.isNotEmpty 
              ? _messages.first.content.substring(0, _messages.first.content.length > 20 ? 20 : _messages.first.content.length)
              : '新对话',
          createdAt: now,
          updatedAt: now,
          messageIds: [],
          isArchived: false,
          userId: '', // 需要提供userId参数
        );
        sessions.add(currentSession);
      } else {
        currentSession = ChatSession(
          id: currentSession.id,
          title: currentSession.title,
          createdAt: currentSession.createdAt,
          updatedAt: now,
          messageIds: currentSession.messageIds,
          isArchived: currentSession.isArchived,
          userId: currentSession.userId,
        );
        
        // 更新会话列表
        for (int i = 0; i < sessions.length; i++) {
          if (sessions[i].id == sessionId) {
            sessions[i] = currentSession;
            break;
          }
        }
      }
      
      await _storageService.saveSessions(sessions);
    } catch (e) {
      if (mounted) {
        // 在生产环境中避免使用print，可以考虑使用日志服务
        debugPrint('保存会话失败: $e');
      }
    }
  }

  Future<void> _sendMessage(String text) async {
    if (_isSending) return;
    
    setState(() {
      _isSending = true;
    });
    
    try {
      // 添加用户消息
      final userMessage = ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        sender: '我',
        content: text,
        timestamp: DateTime.now(),
        isUser: true,
      );
      
      setState(() {
        _messages.add(userMessage);
      });
      
      _scrollToBottom();
      
      // 添加AI思考消息
      final thinkingMessage = ChatMessage(
        id: 'thinking_${DateTime.now().millisecondsSinceEpoch}',
        sender: 'AI助手',
        content: '',
        timestamp: DateTime.now(),
        isUser: false,
        hasThinkingArea: true,
        thinkingContent: '正在思考中...',
      );
      
      setState(() {
        _messages.add(thinkingMessage);
      });
      
      _scrollToBottom();
      
      // 获取当前会话ID和用户ID
      final sessionId = await _storageService.getCurrentSessionId();
      final user = await _storageService.getCurrentUser();
      
      if (sessionId == null || user == null) {
        throw Exception('缺少会话ID或用户ID');
      }
      
      // 调用后端API获取AI回复
      final response = await ApiService.sendMessage(sessionId, text, user.id);
      
      // 移除思考消息并添加实际回复
      setState(() {
        _messages.removeLast(); // 移除思考消息
        
        final aiMessage = ChatMessage(
          id: response.message.id,
          sender: 'AI助手',
          content: response.message.content,
          timestamp: response.message.timestamp,
          isUser: false,
          insights: [
            InsightItem(
              title: '关键要点',
              content: '这是AI回复的关键信息摘要。',
            ),
          ],
        );
        
        _messages.add(aiMessage);
      });
      
      _scrollToBottom();
      await _saveSession();
    } catch (e) {
      // 处理错误
      setState(() {
        if (_messages.isNotEmpty && _messages.last.hasThinkingArea) {
          _messages.removeLast();
        }
        
        final errorMessage = ChatMessage(
          id: 'error_${DateTime.now().millisecondsSinceEpoch}',
          sender: '系统',
          content: '消息发送失败，请稍后重试。\n错误信息: $e',
          timestamp: DateTime.now(),
          isUser: false,
        );
        
        _messages.add(errorMessage);
      });
      
      _scrollToBottom();
    } finally {
      setState(() {
        _isSending = false;
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 聊天头部
        Container(
          padding: const EdgeInsets.all(18),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Color(0xFFE8EBF2)),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'AI 助手',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2D3748),
                ),
              ),
              ElevatedButton.icon(
                onPressed: widget.onNewChat,
                icon: const Icon(Icons.add, size: 18),
                label: Text(widget.isDesktop ? '新建对话' : '新建'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF5D6CF7),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
        
        // 消息列表
        Expanded(
          child: Container(
            color: const Color(0xFFFAFCFF),
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(25),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                // 将ChatMessage转换为Message类型
                final chatMessage = _messages[index];
                final message = Message(
                  id: chatMessage.id,
                  content: chatMessage.content,
                  role: chatMessage.isUser ? 'user' : 'assistant',
                  timestamp: chatMessage.timestamp,
                  insights: chatMessage.insights?.map((item) => Insight(
                    title: item.title,
                    content: item.content,
                    isExpanded: item.isExpanded,
                  )).toList(),
                  isThinking: chatMessage.hasThinkingArea,
                );
                
                return ChatMessageWidget(
                  message: message,
                  isDesktop: widget.isDesktop,
                );
              },
            ),
          ),
        ),
        
        // 输入区域
        ChatInput(
          onSend: _sendMessage,
          isSending: _isSending,
        ),
      ],
    );
  }
}