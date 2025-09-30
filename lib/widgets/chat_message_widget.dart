// 2025-1-15 23:12:41 [Trae] 创建聊天消息组件
// 该文件实现了聊天消息的UI展示，包括用户消息和AI消息

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:ai_chat_app/models/message.dart';

class ChatMessageWidget extends StatefulWidget {
  final Message message;
  final bool isDesktop;

  const ChatMessageWidget({
    super.key,
    required this.message,
    this.isDesktop = false,
  });

  @override
  State<ChatMessageWidget> createState() => _ChatMessageWidgetState();
}

class _ChatMessageWidgetState extends State<ChatMessageWidget> {
  @override
  Widget build(BuildContext context) {
    final isUser = widget.message.role == 'user';
    final maxWidth = widget.isDesktop ? 0.75 : 0.85;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Row(
        mainAxisAlignment: 
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) _buildAvatar(),
          if (!isUser) const SizedBox(width: 18),
          _buildMessageContent(isUser, maxWidth),
          if (isUser) const SizedBox(width: 18),
          if (isUser) _buildAvatar(),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    final isUser = widget.message.role == 'user';
    
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isUser
              ? [Color(0xFFFF6B8A), Color(0xFFFF3366)]
              : [Color(0xFF6378FF), Color(0xFF7C4DFF)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Center(
        child: Text(
          isUser ? '我' : 'AI',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageContent(bool isUser, double maxWidth) {
    return Container(
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * maxWidth),
      child: Column(
        crossAxisAlignment: 
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          // 消息头部
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.message.role == 'user' ? 'You' : 'AI Assistant',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2D3748),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${widget.message.timestamp.hour}:${widget.message.timestamp.minute.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFA0AEC0),
                  ),
                ),
              ],
            ),
          ),
          
          // 思考区域
          if (widget.message.isThinking && !isUser)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Color(0xFFF5F7FF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: const [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5D6CF7)),
                    ),
                  ),
                  SizedBox(width: 8),
                  Text(
                    '正在思考中...',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF5D6CF7),
                    ),
                  ),
                ],
              ),
            ),
          
          // 消息内容
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isUser ? Color(0xFFF0F4FF) : Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(isUser ? 15 : 5),
                topRight: Radius.circular(isUser ? 5 : 15),
                bottomLeft: const Radius.circular(15),
                bottomRight: const Radius.circular(15),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: MarkdownBody(
              data: widget.message.content,
              selectable: true,
              styleSheet: MarkdownStyleSheet(
                p: const TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: Color(0xFF4A5568),
                ),
                code: TextStyle(
                  fontSize: 14,
                  color: isUser ? Color(0xFF3A55E0) : Color(0xFF4A5568),
                ),
                codeblockDecoration: BoxDecoration(
                  color: isUser 
                      ? Color(0xFFE0E7FF) 
                      : Color(0xFFF8FAFF),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          
          // 洞察卡片
          if (widget.message.insights != null && widget.message.insights!.isNotEmpty)
            ...widget.message.insights!.map((insight) => _buildInsightCard(insight)),
        ],
      ),
    );
  }

  Widget _buildInsightCard(Insight insight) {
    return Container(
      margin: const EdgeInsets.only(top: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Color(0xFFE8EBF2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 洞察标题
          Container(
            padding: const EdgeInsets.all(15),
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFF),
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  insight.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF5D6CF7),
                    fontSize: 14,
                  ),
                ),
                Icon(
                  insight.isExpanded 
                      ? Icons.expand_less 
                      : Icons.expand_more,
                  color: const Color(0xFFA0AEC0),
                ),
              ],
            ),
          ),
          
          // 洞察内容
          if (insight.isExpanded)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: Color(0xFFE8EBF2)),
                ),
              ),
              child: Text(
                insight.content,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF5A6C84),
                  height: 1.5,
                ),
              ),
            ),
        ],
      ),
    );
  }
}