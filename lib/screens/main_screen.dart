// This file defines the main screen of the AI chat application.
// It includes the responsive layout with sidebar navigation and chat area.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ai_chat_app/providers/app_provider.dart';
import 'package:ai_chat_app/screens/chat_screen.dart';
import 'package:ai_chat_app/pages/history_page.dart';
import 'package:ai_chat_app/pages/profile_page.dart';

/// Main screen of the application with responsive layout
class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _widgetOptions;

  @override
  void initState() {
    super.initState();
    _widgetOptions = <Widget>[
      ChatScreen(),
      HistoryPage(
        onSessionSelected: (sessionId) {
          // 处理会话选择
        },
        onNewChat: () {
          // 处理新建对话
        },
      ),
      ProfilePage(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);

    return Scaffold(
      body: Row(
        children: [
          // Sidebar for larger screens
          if (MediaQuery.of(context).size.width > 600)
            _buildSidebar(context, appProvider),
          
          // Main content area
          Expanded(
            child: _widgetOptions.elementAt(_selectedIndex),
          ),
        ],
      ),
      // Bottom navigation for smaller screens
      bottomNavigationBar: MediaQuery.of(context).size.width <= 600
          ? BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              currentIndex: _selectedIndex,
              onTap: _onItemTapped,
              items: const <BottomNavigationBarItem>[
                BottomNavigationBarItem(
                  icon: Icon(Icons.chat_bubble),
                  label: 'Chat',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.history),
                  label: 'History',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person),
                  label: 'Profile',
                ),
              ],
            )
          : null,
    );
  }

  /// Builds the sidebar navigation for larger screens
  Widget _buildSidebar(BuildContext context, AppProvider appProvider) {
    return Container(
      width: 260,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF6378ff),
            Color(0xFF7c4dff),
          ],
        ),
      ),
      child: Column(
        children: [
          // App logo and title
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Icon(
                  Icons.chat_bubble,
                  color: Colors.white,
                  size: 32,
                ),
                SizedBox(width: 12),
                Text(
                  'AI Chat',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Divider(color: Colors.white.withValues(alpha: 0.3)),
          
          // Navigation items
          ListTile(
            leading: Icon(Icons.chat_bubble, color: Colors.white),
            title: Text(
              'Chat',
              style: TextStyle(color: Colors.white),
            ),
            selected: _selectedIndex == 0,
            onTap: () => _onItemTapped(0),
          ),
          ListTile(
            leading: Icon(Icons.history, color: Colors.white),
            title: Text(
              'History',
              style: TextStyle(color: Colors.white),
            ),
            selected: _selectedIndex == 1,
            onTap: () => _onItemTapped(1),
          ),
          ListTile(
            leading: Icon(Icons.person, color: Colors.white),
            title: Text(
              'Profile',
              style: TextStyle(color: Colors.white),
            ),
            selected: _selectedIndex == 2,
            onTap: () => _onItemTapped(2),
          ),
          Spacer(),
          
          // User profile section
          if (appProvider.authData != null)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.person,
                      color: Color(0xFF6378ff),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appProvider.authData!.user.username,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Online',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.logout, color: Colors.white),
                    onPressed: () {
                      appProvider.logout();
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/login',
                        (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}