# 2025-1-15 23:12:41 [Trae] 创建后端配置文件
# 该文件定义了后端服务的各种配置参数

import os
from dotenv import load_dotenv

# 加载环境变量
load_dotenv()

class Config:
    """应用配置类"""
    
    # 应用配置
    SECRET_KEY = os.getenv('SECRET_KEY', 'dev-secret-key')
    DEBUG = os.getenv('DEBUG', 'False').lower() == 'true'
    
    # 数据库配置（示例，实际项目中可能使用PostgreSQL或其他数据库）
    DATABASE_URL = os.getenv('DATABASE_URL', 'sqlite:///./app.db')
    
    # OpenAI/Qwen3 API配置 (Ollama)
    OPENAI_API_KEY = os.getenv('OPENAI_API_KEY', 'ollama')  # Ollama不需要API密钥，但必须提供一个值
    OPENAI_API_BASE = os.getenv('OPENAI_API_BASE', 'http://localhost:11434/v1')  # Ollama API地址
    MODEL_NAME = os.getenv('MODEL_NAME', 'qwen3:0.6b')
    
    # 应用设置
    APP_TITLE = "AI Chat Backend"
    APP_DESCRIPTION = "Backend service for AI chat application"
    APP_VERSION = "1.0.0"
    
    # CORS配置
    CORS_ORIGINS = os.getenv('CORS_ORIGINS', '*').split(',')
    
    # 其他配置项
    MAX_MESSAGE_LENGTH = int(os.getenv('MAX_MESSAGE_LENGTH', '1000'))
    SESSION_TIMEOUT_MINUTES = int(os.getenv('SESSION_TIMEOUT_MINUTES', '30'))