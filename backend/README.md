# AI助手后端服务

## 项目概述

AI助手后端服务是为Flutter前端应用提供API接口的Python服务，基于FastAPI框架构建，集成了与Qwen3模型的交互功能。

## 技术栈

- Python 3.8+
- FastAPI - 现代、快速（高性能）的Web框架
- OpenAI Python SDK - 与Qwen3模型交互
- Uvicorn - ASGI服务器
- Pydantic - 数据验证和设置管理

## 项目结构

```
backend/
├── app.py                 # 应用主文件
├── requirements.txt       # 依赖包列表
├── .env                   # 环境变量配置文件
├── README.md             # 项目说明文档
├── config/               # 配置模块
│   ├── __init__.py
│   └── config.py         # 配置类
├── models/               # 数据模型
│   ├── __init__.py
│   ├── user.py           # 用户模型
│   ├── session.py        # 会话模型
│   └── message.py        # 消息模型
├── services/             # 业务逻辑层
│   ├── __init__.py
│   ├── ai_service.py     # AI服务
│   └── database.py       # 数据库服务
├── api/                  # API路由
│   ├── __init__.py
│   ├── chat.py           # 聊天相关API
│   ├── auth.py           # 认证相关API
│   └── users.py          # 用户相关API
└── utils/                # 工具模块
    ├── __init__.py
    └── helpers.py        # 通用辅助函数
```

## 安装和运行

1. 克隆项目到本地：

```bash
git clone <repository-url>
cd backend
```

2. 创建虚拟环境并激活：

```bash
python -m venv venv
source venv/bin/activate  # Linux/Mac
# 或
venv\Scripts\activate     # Windows
```

3. 安装依赖：

```bash
pip install -r requirements.txt
```

4. 配置环境变量：

复制`.env.example`文件为`.env`，并根据需要修改其中的配置项。

5. 运行应用：

```bash
python app.py
```

或者使用uvicorn直接运行：

```bash
uvicorn app:app --host 0.0.0.0 --port 8000 --reload
```

## API文档

启动服务后，可以通过以下地址访问API文档：

- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc

## 配置说明

在`.env`文件中可以配置以下参数：

- `SECRET_KEY`: 应用密钥
- `DEBUG`: 调试模式开关
- `OPENAI_API_KEY`: Qwen3 API密钥
- `OPENAI_API_BASE`: Qwen3 API基础URL
- `MODEL_NAME`: 使用的模型名称
- `CORS_ORIGINS`: CORS允许的源

## 开发指南

### 添加新的API端点

1. 在`api/`目录下创建新的路由文件
2. 在`app.py`中导入并注册路由
3. 实现相应的业务逻辑和服务

### 添加新的数据模型

1. 在`models/`目录下创建新的模型文件
2. 定义Pydantic模型类
3. 在相关服务中使用新模型

## 部署

推荐使用以下方式部署：

1. 使用Docker容器化部署
2. 使用Gunicorn作为WSGI服务器
3. 配置Nginx作为反向代理

## 贡献

欢迎提交Issue和Pull Request来改进项目。

## 许可证

[MIT License](LICENSE)