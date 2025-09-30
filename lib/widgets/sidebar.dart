// 2025-1-15 23:12:41 [Trae] 创建侧边栏导航组件
// 该文件实现了响应式侧边栏导航，兼容手机、平板和桌面设备

import 'package:flutter/material.dart';

class Sidebar extends StatefulWidget {
  final Function(int) onItemSelected;
  final int selectedIndex;
  final bool isDesktop;

  const Sidebar({
    super.key,
    required this.onItemSelected,
    required this.selectedIndex,
    this.isDesktop = false,
  });

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> {
  @override
  Widget build(BuildContext context) {
    final isExpanded = widget.isDesktop;
    
    return Container(
      width: isExpanded ? 260 : 80,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF6378FF),
            Color(0xFF7C4DFF),
          ],
        ),
      ),
      child: Column(
        children: [
          // Logo区域
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      'AI',
                      style: TextStyle(
                        color: Color(0xFF5D6CF7),
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                if (isExpanded)
                  Padding(
                    padding: const EdgeInsets.only(left: 15.0),
                    child: Text(
                      'SmartChat',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // 导航项
          _buildNavItem(0, Icons.chat_bubble_outline, '聊天', isExpanded),
          _buildNavItem(1, Icons.history, '历史', isExpanded),
          _buildNavItem(2, Icons.star_border, '收藏', isExpanded),
          _buildNavItem(3, Icons.settings, '设置', isExpanded),
          const Spacer(),
          _buildNavItem(4, Icons.person, '我的', isExpanded),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label, bool isExpanded) {
    final isSelected = widget.selectedIndex == index;
    
    return GestureDetector(
      onTap: () => widget.onItemSelected(index),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isExpanded ? 25 : 20,
          vertical: 15,
        ),
        margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
        decoration: BoxDecoration(
          color: isSelected 
                ? Colors.white.withValues(alpha: 0.15) 
                : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
                icon,
                color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.8),
                size: 20,
              ),
            if (isExpanded)
              Padding(
                padding: const EdgeInsets.only(left: 20.0),
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected 
                        ? Colors.white 
                        : Colors.white.withValues(alpha: 0.8),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}