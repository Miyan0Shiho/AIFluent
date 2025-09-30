# 2025-1-15 23:12:41 [Trae] 创建后端消息模型文件
# 该文件定义了消息数据模型

from pydantic import BaseModel
from typing import List, Optional
from datetime import datetime

class Message(BaseModel):
    """消息数据模型"""
    id: str
    content: str
    role: str  # "user" 或 "assistant"
    timestamp: datetime
    insights: Optional[List[dict]] = None
    is_thinking: Optional[bool] = False

    class Config:
        orm_mode = True