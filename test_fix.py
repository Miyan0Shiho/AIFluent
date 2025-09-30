import requests
import json

# 测试登录功能
def test_login():
    print("测试登录功能...")
    url = "http://localhost:8000/api/auth/login"
    payload = {
        "username": "testuser3",
        "password": "testpassword123"
    }
    headers = {"Content-Type": "application/json"}
    
    response = requests.post(url, data=json.dumps(payload), headers=headers)
    
    print(f"状态码: {response.status_code}")
    print(f"响应内容: {response.text}")
    
    if response.status_code == 200:
        print("✓ 登录成功")
        return True
    else:
        print("✗ 登录失败")
        return False

# 测试注册功能
def test_register():
    print("\n测试注册功能...")
    url = "http://localhost:8000/api/auth/register"
    # 使用随机用户名避免重复注册
    import random
    username = f"newuser{random.randint(1000, 9999)}"
    payload = {
        "username": username,
        "email": f"{username}@example.com",
        "password": "newpassword123"
    }
    headers = {"Content-Type": "application/json"}
    
    response = requests.post(url, data=json.dumps(payload), headers=headers)
    
    print(f"状态码: {response.status_code}")
    print(f"响应内容: {response.text}")
    
    if response.status_code == 200:
        print("✓ 注册成功")
        return True
    else:
        print("✗ 注册失败")
        return False

if __name__ == "__main__":
    print("开始测试修复后的认证功能...")
    login_success = test_login()
    register_success = test_register()
    
    if login_success and register_success:
        print("\n🎉 认证功能修复成功！")
    else:
        print("\n❌ 认证功能仍有问题")