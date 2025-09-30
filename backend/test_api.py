# 2025-1-15 23:12:41 [Trae] 创建后端API测试脚本
# 该脚本用于测试后端API是否正常工作

import requests
import json
import time

# API基础URL
BASE_URL = "http://localhost:8000"

def test_health_check():
    """测试健康检查端点"""
    print("测试健康检查端点...")
    try:
        response = requests.get(f"{BASE_URL}/health")
        if response.status_code == 200:
            print("✓ 健康检查通过")
            print(f"  响应: {response.json()}")
        else:
            print(f"✗ 健康检查失败，状态码: {response.status_code}")
    except Exception as e:
        print(f"✗ 健康检查出错: {str(e)}")

def test_root():
    """测试根路径端点"""
    print("\n测试根路径端点...")
    try:
        response = requests.get(f"{BASE_URL}/")
        if response.status_code == 200:
            print("✓ 根路径访问成功")
            print(f"  响应: {response.json()}")
        else:
            print(f"✗ 根路径访问失败，状态码: {response.status_code}")
    except Exception as e:
        print(f"✗ 根路径访问出错: {str(e)}")

def test_docs():
    """测试API文档端点"""
    print("\n测试API文档端点...")
    try:
        response = requests.get(f"{BASE_URL}/docs")
        if response.status_code == 200:
            print("✓ API文档访问成功")
        else:
            print(f"✗ API文档访问失败，状态码: {response.status_code}")
    except Exception as e:
        print(f"✗ API文档访问出错: {str(e)}")

def test_create_user():
    """测试创建用户"""
    print("\n测试创建用户...")
    try:
        # 用户数据
        user_data = {
            "username": "testuser",
            "email": "test@example.com",
            "password": "testpassword"
        }
        
        response = requests.post(f"{BASE_URL}/api/auth/register", json=user_data)
        if response.status_code == 200:
            print("✓ 用户创建成功")
            print(f"  响应: {response.json()}")
            return response.json()["user"]["id"]
        else:
            print(f"✗ 用户创建失败，状态码: {response.status_code}")
            print(f"  错误信息: {response.text}")
            return None
    except Exception as e:
        print(f"✗ 用户创建出错: {str(e)}")
        return None

def test_login():
    """测试用户登录"""
    print("\n测试用户登录...")
    try:
        # 登录数据
        login_data = {
            "username": "testuser",
            "password": "testpassword"
        }
        
        response = requests.post(f"{BASE_URL}/api/auth/login", json=login_data)
        if response.status_code == 200:
            print("✓ 用户登录成功")
            print(f"  响应: {response.json()}")
            return response.json()["auth_data"]["token"]
        else:
            print(f"✗ 用户登录失败，状态码: {response.status_code}")
            print(f"  错误信息: {response.text}")
            return None
    except Exception as e:
        print(f"✗ 用户登录出错: {str(e)}")
        return None

def test_create_session(user_id):
    """测试创建会话"""
    print("\n测试创建会话...")
    try:
        # 会话数据
        session_data = {
            "title": "测试会话",
            "user_id": user_id
        }
        
        response = requests.post(f"{BASE_URL}/api/sessions", json=session_data)
        if response.status_code == 200:
            print("✓ 会话创建成功")
            print(f"  响应: {response.json()}")
            return response.json()["session"]["id"]
        else:
            print(f"✗ 会话创建失败，状态码: {response.status_code}")
            print(f"  错误信息: {response.text}")
            return None
    except Exception as e:
        print(f"✗ 会话创建出错: {str(e)}")
        return None

def main():
    """主函数"""
    print("开始测试后端API...")
    print("=" * 50)
    
    # 测试基础端点
    test_health_check()
    test_root()
    test_docs()
    
    # 测试用户相关功能
    user_id = test_create_user()
    if user_id:
        token = test_login()
        if token:
            session_id = test_create_session(user_id)
    
    print("\n" + "=" * 50)
    print("API测试完成")

if __name__ == "__main__":
    main()