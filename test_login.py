import requests
import json

# 测试登录功能
def test_login():
    url = "http://localhost:8000/api/auth/login"
    headers = {"Content-Type": "application/json"}
    
    # 测试正确的用户名和密码
    payload = {
        "username": "testuser3",
        "password": "testpassword123"
    }
    
    response = requests.post(url, headers=headers, data=json.dumps(payload))
    print(f"Status Code: {response.status_code}")
    print(f"Response: {response.json()}")
    
    # 测试错误的密码
    payload_wrong = {
        "username": "testuser3",
        "password": "wrongpassword"
    }
    
    response = requests.post(url, headers=headers, data=json.dumps(payload_wrong))
    print(f"\nWrong password - Status Code: {response.status_code}")
    print(f"Response: {response.json()}")
    
    # 测试不存在的用户
    payload_nonexistent = {
        "username": "nonexistentuser",
        "password": "anypassword"
    }
    
    response = requests.post(url, headers=headers, data=json.dumps(payload_nonexistent))
    print(f"\nNonexistent user - Status Code: {response.status_code}")
    print(f"Response: {response.json()}")

if __name__ == "__main__":
    test_login()