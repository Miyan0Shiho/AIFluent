# 2025-1-15 23:12:41 [Trae] 创建后端用户模型文件
# 该文件定义了用户数据模型

from pydantic import BaseModel
from typing import Optional
from datetime import datetime

class User(BaseModel):
    """用户数据模型"""
    id: str
    username: str
    email: str
    password: Optional[str] = None  # 密码字段
    phone_number: Optional[str] = None
    avatar_url: Optional[str] = None
    created_at: datetime
    updated_at: datetime
    subscription_plan: str
    subscription_expiry: datetime

    class Config:
        orm_mode = True