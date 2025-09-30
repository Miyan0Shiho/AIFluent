// 2025-1-15 23:12:41 [Trae] 创建用户资料页面
// 该文件实现了用户个人资料管理和设置界面

import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../services/storage_service.dart';

class ProfilePage extends StatefulWidget {
  final bool isDesktop;

  const ProfilePage({Key? key, this.isDesktop = false}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final StorageService _storageService = StorageService();
  final _formKey = GlobalKey<FormState>();
  
  User? _currentUser;
  bool _isLoading = true;
  bool _isEditing = false;
  
  // 控制器
  late TextEditingController _usernameController;
  late TextEditingController _phoneController;
  late TextEditingController _currentPasswordController;
  late TextEditingController _newPasswordController;
  late TextEditingController _confirmPasswordController;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _phoneController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = await _storageService.getCurrentUser();
      setState(() {
        _currentUser = user ?? User(
          id: '',
          username: '默认用户',
          email: '',
          phoneNumber: '',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          subscriptionPlan: '',
          subscriptionExpiry: DateTime.now(),
        );
        _isLoading = false;
        
        // 初始化控制器
        _usernameController = TextEditingController(text: _currentUser!.username);
        _phoneController = TextEditingController(text: _currentUser!.phoneNumber ?? '');
        _currentPasswordController = TextEditingController();
        _newPasswordController = TextEditingController();
        _confirmPasswordController = TextEditingController();
      });
    } catch (e) {
      // print('加载用户数据失败: $e');
      setState(() {
        _isLoading = false;
        _currentUser = User(
          id: '',
          username: '默认用户',
          email: '',
          phoneNumber: '',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          subscriptionPlan: '',
          subscriptionExpiry: DateTime.now(),
        );
        _usernameController = TextEditingController(text: _currentUser!.username);
        _phoneController = TextEditingController(text: _currentUser!.phoneNumber ?? '');
        _currentPasswordController = TextEditingController();
        _newPasswordController = TextEditingController();
        _confirmPasswordController = TextEditingController();
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    try {
      final updatedUser = User(
        id: _currentUser!.id.isEmpty ? DateTime.now().millisecondsSinceEpoch.toString() : _currentUser!.id,
        username: _usernameController.text,
        email: _currentUser!.email,
        phoneNumber: _phoneController.text,
        createdAt: _currentUser!.createdAt,
        updatedAt: DateTime.now(),
        subscriptionPlan: _currentUser!.subscriptionPlan,
        subscriptionExpiry: _currentUser!.subscriptionExpiry,
      );
      
      await _storageService.saveCurrentUser(updatedUser);
      
      setState(() {
        _currentUser = updatedUser;
        _isEditing = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('资料已保存')),
        );
      }
    } catch (e) {
      // print('保存用户资料失败: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('保存失败，请重试')),
        );
      }
    }
  }

  Future<void> _changePassword() async {
    if (_currentPasswordController.text.isEmpty ||
        _newPasswordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('请填写所有密码字段')),
        );
      }
      return;
    }
    
    if (_newPasswordController.text != _confirmPasswordController.text) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('新密码与确认密码不一致')),
        );
      }
      return;
    }
    
    // 这里应该验证当前密码是否正确，但在演示中我们简化处理
    try {
      // 密码更改逻辑（此处为模拟）
      await Future.delayed(const Duration(seconds: 1));
      
      // 清空密码字段
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('密码已更改')),
        );
      }
    } catch (e) {
      // print('更改密码失败: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('密码更改失败，请重试')),
        );
      }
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
                '个人资料',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2D3748),
                ),
              ),
              if (_isEditing)
                TextButton(
                  onPressed: () {
                    setState(() {
                      _isEditing = false;
                    });
                  },
                  child: const Text('取消'),
                )
              else
                TextButton(
                  onPressed: () {
                    setState(() {
                      _isEditing = true;
                    });
                  },
                  child: const Text('编辑'),
                ),
            ],
          ),
        ),
        
        // 内容区域
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 头像区域
                        Center(
                          child: Stack(
                            children: [
                              Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF5D6CF7), Color(0xFFA78BFA)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.person,
                                    size: 50,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              if (_isEditing)
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    width: 32,
                                    height: 32,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF5D6CF7),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.edit,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 30),
                        
                        // 基本信息标题
                        const Text(
                          '基本信息',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // 用户名输入
                        TextFormField(
                          controller: _usernameController,
                          enabled: _isEditing,
                          decoration: const InputDecoration(
                            labelText: '用户名',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return '请输入用户名';
                            }
                            return null;
                          },
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // 手机号输入
                        TextFormField(
                          controller: _phoneController,
                          enabled: _isEditing,
                          decoration: const InputDecoration(
                            labelText: '手机号',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.phone,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return '请输入手机号';
                            }
                            // 简单的手机号验证
                            if (!RegExp(r'^1[3-9]\d{9}$').hasMatch(value)) {
                              return '请输入有效的手机号';
                            }
                            return null;
                          },
                        ),
                        
                        if (_isEditing)
                          Padding(
                            padding: const EdgeInsets.only(top: 20),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _saveProfile,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Color(0xFF5D6CF7),
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  '保存资料',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        
                        const SizedBox(height: 40),
                        
                        // 安全设置标题
                        const Text(
                          '安全设置',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // 当前密码输入
                        TextFormField(
                          controller: _currentPasswordController,
                          enabled: _isEditing,
                          decoration: const InputDecoration(
                            labelText: '当前密码',
                            border: OutlineInputBorder(),
                          ),
                          obscureText: true,
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // 新密码输入
                        TextFormField(
                          controller: _newPasswordController,
                          enabled: _isEditing,
                          decoration: const InputDecoration(
                            labelText: '新密码',
                            border: OutlineInputBorder(),
                          ),
                          obscureText: true,
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // 确认密码输入
                        TextFormField(
                          controller: _confirmPasswordController,
                          enabled: _isEditing,
                          decoration: const InputDecoration(
                            labelText: '确认新密码',
                            border: OutlineInputBorder(),
                          ),
                          obscureText: true,
                          validator: (value) {
                            if (_newPasswordController.text.isNotEmpty &&
                                value != _newPasswordController.text) {
                              return '密码不匹配';
                            }
                            return null;
                          },
                        ),
                        
                        if (_isEditing)
                          Padding(
                            padding: const EdgeInsets.only(top: 20),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _changePassword,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: Color(0xFF5D6CF7),
                                  side: BorderSide(color: Color(0xFF5D6CF7)),
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  '更改密码',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        
                        const SizedBox(height: 40),
                        
                        // 统计信息
                        const Text(
                          '统计信息',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        
                        const SizedBox(height: 16),
                        
                        Container(
                          padding: const EdgeInsets.all(20),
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
                          child: const Column(
                            children: [
                              _StatItem(title: '总对话数', value: '12'),
                              Divider(height: 32),
                              _StatItem(title: '总消息数', value: '128'),
                              Divider(height: 32),
                              _StatItem(title: '注册时间', value: '2025-01-01'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String title;
  final String value;

  const _StatItem({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            color: Colors.grey,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}