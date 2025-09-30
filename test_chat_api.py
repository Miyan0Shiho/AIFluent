#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
测试聊天API功能的脚本
此脚本用于验证后端API的聊天功能是否正常工作
"""

import requests
import json
import time

# API基础URL
BASE_URL = "http://localhost:8000"

def test_login():
    """测试用户登录功能"""
    print("正在测试用户登录...")
    
    # 登录数据
    login_data = {
        "username": "testuser3",
        "password": "testpassword123"
    }
    
    try:
        # 发送登录请求
        response = requests.post(f"{BASE_URL}/api/auth/login", json=login_data)
        if response.status_code == 200:
            login_result = response.json()
            print("登录成功!")
            print(f"用户信息: {login_result}")
            return login_result["token"], login_result["user_id"]
        else:
            print(f"登录失败: {response.status_code} - {response.text}")
            return None, None
    except Exception as e:
        print(f"登录请求出错: {e}")
        return None, None

def test_create_session(token, user_id):
    """测试创建聊天会话"""
    print("\n正在测试创建聊天会话...")
    
    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json"
    }
    
    session_data = {
        "title": "测试会话",
        "user_id": user_id
    }
    
    try:
        response = requests.post(
            f"{BASE_URL}/api/sessions", 
            headers=headers, 
            json=session_data
        )
        if response.status_code == 200:
            session_result = response.json()
            print("会话创建成功!")
            print(f"会话信息: {session_result}")
            return session_result["session"]["id"]
        else:
            print(f"会话创建失败: {response.status_code} - {response.text}")
            return None
    except Exception as e:
        print(f"创建会话请求出错: {e}")
        return None

def test_chat_message(token, session_id, user_id, message):
    """测试发送聊天消息"""
    print(f"\n正在测试发送消息: {message}")
    
    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json"
    }
    
    chat_data = {
        "content": message,
        "session_id": session_id
    }
    
    try:
        response = requests.post(
            f"{BASE_URL}/api/chat", 
            headers=headers, 
            json=chat_data
        )
        if response.status_code == 200:
            chat_result = response.json()
            print("消息发送成功!")
            print(f"AI回复: {chat_result['message']['content']}")
            return chat_result
        else:
            print(f"消息发送失败: {response.status_code} - {response.text}")
            return None
    except Exception as e:
        print(f"发送消息请求出错: {e}")
        return None

def main():
    """主测试函数"""
    print("开始测试聊天API功能...")
    print("=" * 50)
    
    # 1. 测试登录
    token, user_id = test_login()
    if not token or not user_id:
        print("登录失败，无法继续测试")
        return
    
    # 2. 测试创建会话
    session_id = test_create_session(token, user_id)
    if not session_id:
        print("会话创建失败，无法继续测试")
        return
    
    # 3. 测试发送消息
    test_messages = [
        "你好，AI助手!",
        "你能告诉我今天的天气怎么样吗？",
        "请给我讲一个有趣的笑话"
    ]
    
    for msg in test_messages:
        result = test_chat_message(token, session_id, user_id, msg)
        if result:
            print(f"AI回复: {result['message']['content']}")
        time.sleep(1)  # 避免请求过于频繁
    
    print("\n" + "=" * 50)
    print("聊天API功能测试完成!")

if __name__ == "__main__":
    main()