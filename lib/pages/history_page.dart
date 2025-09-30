// 2025-1-15 23:12:41 [Trae] 创建历史记录页面
// 该文件实现了历史对话记录浏览界面

import 'package:flutter/material.dart';
import '../../models/chat_session.dart';
import '../../services/storage_service.dart';

class HistoryPage extends StatefulWidget {
  final Function(String) onSessionSelected;
  final VoidCallback onNewChat;
  final bool isDesktop;

  const HistoryPage({
    Key? key,
    required this.onSessionSelected,
    required this.onNewChat,
    this.isDesktop = false,
  }) : super(key: key);

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final StorageService _storageService = StorageService();
  List<ChatSession> _sessions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final sessions = await _storageService.getSessions();
      setState(() {
        _sessions = sessions.reversed.toList(); // 最新会话在前
        _isLoading = false;
      });
    } catch (e) {
      // print('加载会话失败: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteSession(String sessionId) async {
    try {
      final updatedSessions = _sessions.where((s) => s.id != sessionId).toList();
      await _storageService.saveSessions(updatedSessions);
      
      // 如果删除的是当前会话，清除当前会话ID
      final currentSessionId = await _storageService.getCurrentSessionId();
      if (currentSessionId == sessionId) {
        await _storageService.saveCurrentSessionId('');
      }
      
      setState(() {
        _sessions = updatedSessions;
      });
      
      // 显示提示
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('会话已删除')),
        );
      }
    } catch (e) {
      // print('删除会话失败: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('删除失败')),
        );
      }
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return '今天 ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return '昨天 ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays < 7) {
      return '${date.month}-${date.day} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else {
      return '${date.year}-${date.month}-${date.day}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 页面头部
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
                '历史记录',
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
        
        // 内容区域
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _sessions.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.history,
                            size: 64,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            '暂无历史记录',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: _sessions.length,
                      itemBuilder: (context, index) {
                        final session = _sessions[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withValues(alpha: 0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            title: Text(
                              session.title.isEmpty ? '新对话' : session.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 16,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              _formatDate(session.updatedAt),
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 14,
                              ),
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'delete') {
                                  showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title: const Text('确认删除'),
                                        content: const Text('确定要删除这个会话吗？此操作不可撤销。'),
                                        actions: [
                                          TextButton(
                                            onPressed: Navigator.of(context).pop,
                                            child: const Text('取消'),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              Navigator.of(context).pop();
                                              _deleteSession(session.id);
                                            },
                                            child: const Text(
                                              '删除',
                                              style: TextStyle(color: Colors.red),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                }
                              },
                              itemBuilder: (BuildContext context) {
                                return [
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Text('删除'),
                                  ),
                                ];
                              },
                            ),
                            onTap: () => widget.onSessionSelected(session.id),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}