# 2025-1-15 23:12:41 [Trae] 创建后端聊天API路由文件
# 2025-1-16 14:00:00 [Trae] 添加详细的日志记录功能
# 该文件实现了聊天相关的API端点

from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from typing import List, Optional
from services.ai_service import ai_service
from services.database import db_service
from models.message import Message
from models.session import ChatSession
from datetime import datetime
import uuid
import logging

# 配置日志
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# 创建路由路由器
router = APIRouter(prefix="/api", tags=["chat"])

# 请求和响应模型
class ChatRequest(BaseModel):
    content: str
    session_id: str

class ChatResponse(BaseModel):
    message: Message

class SessionCreateRequest(BaseModel):
    title: str
    user_id: str

class SessionResponse(BaseModel):
    session: ChatSession

class SessionsResponse(BaseModel):
    sessions: List[ChatSession]

class ModelsResponse(BaseModel):
    models: List[str]

# API端点
@router.get("/models", response_model=ModelsResponse)
async def list_models():
    """获取可用模型列表"""
    try:
        logger.info("收到获取模型列表请求")
        
        # 调用AI服务获取模型列表
        models = ai_service.list_models()
        logger.info(f"获取到 {len(models)} 个模型")
        
        return ModelsResponse(models=models)
    except Exception as e:
        logger.error(f"获取模型列表时出错: {str(e)}")
        raise HTTPException(status_code=500, detail=f"获取模型列表时出错: {str(e)}")

@router.post("/chat", response_model=ChatResponse)
async def chat(request: ChatRequest):
    """处理聊天请求"""
    try:
        logger.info(f"收到聊天请求 - 会话ID: {request.session_id}, 内容: {request.content}")
        
        # 获取会话
        session = db_service.get_session(request.session_id)
        if not session:
            logger.error(f"会话未找到: {request.session_id}")
            raise HTTPException(status_code=404, detail="会话未找到")
        
        # 获取会话中的所有消息
        messages = db_service.get_session_messages(request.session_id)
        logger.info(f"从会话中获取到 {len(messages)} 条历史消息")
        
        # 构建对话历史
        conversation = []
        
        # 添加系统提示（如果需要）
        # conversation.append({
        #     "role": "system",
        #     "content": "你是一个智能AI助手，能够帮助用户解答各种问题。"
        # })
        
        # 添加历史消息
        for msg in messages:
            conversation.append({
                "role": msg.role,
                "content": msg.content
            })
        
        # 添加当前用户消息
        conversation.append({
            "role": "user",
            "content": request.content
        })
        
        logger.info("调用AI服务生成响应...")
        # 调用AI服务生成响应
        ai_response = ai_service.generate_response(conversation)
        
        # 创建用户消息记录
        user_message = Message(
            id=str(uuid.uuid4()),
            content=request.content,
            role="user",
            timestamp=datetime.now()
        )
        
        # 保存用户消息
        db_service.create_message(user_message)
        logger.info(f"用户消息已保存 - ID: {user_message.id}")
        
        # 将用户消息ID添加到会话中
        session.message_ids.append(user_message.id)
        db_service.update_session(session.id, {"message_ids": session.message_ids})
        
        # 创建AI消息记录
        ai_message = Message(
            id=str(uuid.uuid4()),
            content=ai_response["content"],
            role="assistant",
            timestamp=datetime.now()
        )
        
        # 保存AI消息
        db_service.create_message(ai_message)
        logger.info(f"AI消息已保存 - ID: {ai_message.id}")
        
        # 将AI消息ID添加到会话中
        session.message_ids.append(ai_message.id)
        db_service.update_session(session.id, {"message_ids": session.message_ids})
        
        # 更新会话更新时间
        db_service.update_session(session.id, {"updated_at": datetime.now()})
        
        logger.info("聊天请求处理完成")
        return ChatResponse(message=ai_message)
    except Exception as e:
        logger.error(f"处理聊天请求时出错: {str(e)}")
        raise HTTPException(status_code=500, detail=f"处理聊天请求时出错: {str(e)}")

@router.post("/sessions", response_model=SessionResponse)
async def create_session(request: SessionCreateRequest):
    """创建新的聊天会话"""
    try:
        logger.info(f"收到创建会话请求 - 用户ID: {request.user_id}, 标题: {request.title}")
        
        # 验证用户是否存在
        user = db_service.get_user(request.user_id)
        if not user:
            logger.error(f"用户未找到: {request.user_id}")
            raise HTTPException(status_code=404, detail="用户未找到")
        
        # 创建新会话
        new_session = ChatSession(
            id=str(uuid.uuid4()),
            title=request.title,
            created_at=datetime.now(),
            updated_at=datetime.now(),
            message_ids=[],
            is_archived=False,
            user_id=request.user_id
        )
        
        # 保存会话
        db_service.create_session(new_session)
        logger.info(f"会话创建成功 - ID: {new_session.id}")
        
        return SessionResponse(session=new_session)
    except Exception as e:
        logger.error(f"创建会话时出错: {str(e)}")
        raise HTTPException(status_code=500, detail=f"创建会话时出错: {str(e)}")

@router.get("/sessions", response_model=SessionsResponse)
async def get_sessions(user_id: str):
    """获取用户的所有聊天会话"""
    try:
        logger.info(f"收到获取会话列表请求 - 用户ID: {user_id}")
        
        # 验证用户是否存在
        user = db_service.get_user(user_id)
        if not user:
            logger.error(f"用户未找到: {user_id}")
            raise HTTPException(status_code=404, detail="用户未找到")
        
        # 获取用户的会话
        user_sessions = db_service.get_user_sessions(user_id)
        logger.info(f"获取到 {len(user_sessions)} 个会话")
        
        return SessionsResponse(sessions=user_sessions)
    except Exception as e:
        logger.error(f"获取会话列表时出错: {str(e)}")
        raise HTTPException(status_code=500, detail=f"获取会话列表时出错: {str(e)}")