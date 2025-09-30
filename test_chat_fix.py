#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
测试脚本用于验证和修复聊天功能问题
"""

import requests
import json
import time

def test_chat_functionality():
    """测试聊天功能"""
    print("开始测试聊天功能...")
    
    # 1. 先测试认证功能
    print("\n1. 测试用户认证...")
    login_data = {
        "username": "testuser3",
        "password": "password123"
    }
    
    try:
        login_response = requests.post(
            "http://localhost:8000/api/auth/login",
            json=login_data
        )
        print(f"登录响应状态码: {login_response.status_code}")
        if login_response.status_code == 200:
            auth_data = login_response.json()
            print("登录成功!")
            print(f"认证数据: {json.dumps(auth_data, indent=2, ensure_ascii=False)}")
            token = auth_data.get("token")
            user_id = auth_data.get("user_id")
        else:
            print(f"登录失败: {login_response.text}")
            return
    except Exception as e:
        print(f"登录请求出错: {e}")
        return
    
    # 2. 测试创建会话
    print("\n2. 测试创建聊天会话...")
    session_data = {
        "title": "测试会话",
        "user_id": user_id
    }
    
    try:
        session_response = requests.post(
            "http://localhost:8000/api/sessions",
            json=session_data,
            headers={"Authorization": f"Bearer {token}"}
        )
        print(f"创建会话响应状态码: {session_response.status_code}")
        if session_response.status_code == 200:
            session_data = session_response.json()
            print("会话创建成功!")
            session_id = session_data["session"]["id"]
            print(f"会话ID: {session_id}")
        else:
            print(f"会话创建失败: {session_response.text}")
            return
    except Exception as e:
        print(f"创建会话请求出错: {e}")
        return
    
    # 3. 测试发送消息
    print("\n3. 测试发送消息...")
    message_data = {
        "content": "你好，这是一个测试消息",
        "session_id": session_id
    }
    
    try:
        message_response = requests.post(
            "http://localhost:8000/api/chat",
            json=message_data,
            headers={"Authorization": f"Bearer {token}"}
        )
        print(f"发送消息响应状态码: {message_response.status_code}")
        if message_response.status_code == 200:
            response_data = message_response.json()
            print("消息发送成功!")
            print(f"AI回复: {json.dumps(response_data, indent=2, ensure_ascii=False)}")
        else:
            print(f"消息发送失败: {message_response.text}")
            # 尝试不带认证头发送
            print("尝试不带认证头发送消息...")
            message_response = requests.post(
                "http://localhost:8000/api/chat",
                json=message_data
            )
            print(f"无认证头发送消息响应状态码: {message_response.status_code}")
            if message_response.status_code == 200:
                response_data = message_response.json()
                print("无认证头消息发送成功!")
                print(f"AI回复: {json.dumps(response_data, indent=2, ensure_ascii=False)}")
            else:
                print(f"无认证头消息发送也失败: {message_response.text}")
    except Exception as e:
        print(f"发送消息请求出错: {e}")
        return

def test_backend_health():
    """测试后端服务健康状态"""
    print("\n测试后端服务健康状态...")
    try:
        response = requests.get("http://localhost:8000/health")
        print(f"健康检查响应状态码: {response.status_code}")
        if response.status_code == 200:
            health_data = response.json()
            print(f"健康状态: {json.dumps(health_data, indent=2, ensure_ascii=False)}")
        else:
            print(f"健康检查失败: {response.text}")
    except Exception as e:
        print(f"健康检查请求出错: {e}")

if __name__ == "__main__":
    print("=== AI聊天应用功能测试 ===")
    test_backend_health()
    test_chat_functionality()
    print("\n=== 测试完成 ===")