# 2025-1-15 23:12:41 [Trae] 创建后端Python服务文件
# 该文件实现了与本地Qwen3模型交互的Python后端服务

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from config.config import Config
from api.chat import router as chat_router
from api.auth import router as auth_router
from api.users import router as users_router
import os

# 初始化FastAPI应用
app = FastAPI(
    title=Config.APP_TITLE,
    description=Config.APP_DESCRIPTION,
    version=Config.APP_VERSION
)

# 添加CORS中间件
app.add_middleware(
    CORSMiddleware,
    allow_origins=Config.CORS_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# 包含路由
app.include_router(chat_router)
app.include_router(auth_router)
app.include_router(users_router)

# 根路径端点
@app.get("/")
async def root():
    """根路径端点"""
    return {
        "message": "AI助手后端服务正在运行",
        "version": Config.APP_VERSION,
        "docs": "/docs",
        "redoc": "/redoc"
    }

# 健康检查端点
@app.get("/health")
async def health_check():
    """健康检查端点"""
    return {
        "status": "healthy",
        "message": "AI助手后端服务运行正常"
    }

# 主程序入口
if __name__ == "__main__":
    import uvicorn
    
    print("启动AI助手后端服务...")
    print(f"文档地址: http://localhost:8000/docs")
    
    # 启动服务器
    uvicorn.run(
        "app:app",
        host="0.0.0.0",
        port=8000,
        reload=Config.DEBUG,
        workers=1
    )