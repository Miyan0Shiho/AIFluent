# 2025-1-15 23:12:41 [Trae] 创建后端会话模型文件
# 该文件定义了聊天会话数据模型

from pydantic import BaseModel
from typing import List
from datetime import datetime

class ChatSession(BaseModel):
    """聊天会话数据模型"""
    id: str
    title: str
    created_at: datetime
    updated_at: datetime
    message_ids: List[str]
    is_archived: bool
    user_id: str

    class Config:
        orm_mode = True