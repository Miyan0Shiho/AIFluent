// This file defines the message widget for displaying individual chat messages.
// It includes styling for user and AI messages, as well as timestamp and avatar display.

import 'package:flutter/material.dart';
import 'package:ai_chat_app/models/message.dart';

/// Widget for displaying a single chat message
class MessageWidget extends StatelessWidget {
  final Message message;

  const MessageWidget({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == 'user';
    
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: 
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          // Avatar
          if (!isUser)
            Container(
              margin: EdgeInsets.only(right: 8),
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF6378ff),
                    Color(0xFF7c4dff),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.android,
                color: Colors.white,
                size: 16,
              ),
            ),
          
          // Message bubble
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.7,
            ),
            padding: EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isUser 
                  ? Color(0xFFf0f4ff) 
                  : Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
                bottomLeft: Radius.circular(isUser ? 15 : 0),
                bottomRight: Radius.circular(isUser ? 0 : 15),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 5,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Message content
                Text(
                  message.content,
                  style: TextStyle(
                    color: Color(0xFF4a5568),
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 8),
                // Message metadata
                Row(
                  children: [
                    Text(
                      message.role == 'user' 
                          ? 'You' 
                          : 'AI Assistant',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2d3748),
                        fontSize: 12,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      '${message.timestamp.hour}:${message.timestamp.minute.toString().padLeft(2, '0')}',
                      style: TextStyle(
                        color: Color(0xFFa0aec0),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // User avatar
          if (isUser)
            Container(
              margin: EdgeInsets.only(left: 8),
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Color(0xFF5d6cf7),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person,
                color: Colors.white,
                size: 16,
              ),
            ),
        ],
      ),
    );
  }
}