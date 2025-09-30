# 2025-1-15 23:12:41 [Trae] 创建后端用户API路由文件
# 该文件实现了用户相关的API端点

from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from typing import Optional
from services.database import db_service
from models.user import User
from datetime import datetime

# 创建路由路由器
router = APIRouter(prefix="/api/users", tags=["users"])

# 请求和响应模型
class UserUpdateRequest(BaseModel):
    username: Optional[str] = None
    email: Optional[str] = None
    phone_number: Optional[str] = None
    avatar_url: Optional[str] = None

class UserUpdateResponse(BaseModel):
    user: User

# API端点
@router.put("/{user_id}", response_model=UserUpdateResponse)
async def update_user(user_id: str, request: UserUpdateRequest):
    """更新用户资料"""
    try:
        # 验证用户是否存在
        user = db_service.get_user(user_id)
        if not user:
            raise HTTPException(status_code=404, detail="用户未找到")
        
        # 准备更新数据
        update_data = {}
        if request.username is not None:
            update_data["username"] = request.username
        if request.email is not None:
            update_data["email"] = request.email
        if request.phone_number is not None:
            update_data["phone_number"] = request.phone_number
        if request.avatar_url is not None:
            update_data["avatar_url"] = request.avatar_url
        
        # 更新用户
        updated_user = db_service.update_user(user_id, update_data)
        if not updated_user:
            raise HTTPException(status_code=500, detail="更新用户失败")
        
        return UserUpdateResponse(user=updated_user)
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"更新用户资料时出错: {str(e)}")

@router.get("/{user_id}", response_model=User)
async def get_user(user_id: str):
    """获取用户信息"""
    try:
        # 获取用户
        user = db_service.get_user(user_id)
        if not user:
            raise HTTPException(status_code=404, detail="用户未找到")
        
        return user
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"获取用户信息时出错: {str(e)}")

@router.delete("/{user_id}")
async def delete_user(user_id: str):
    """删除用户"""
    try:
        # 删除用户
        success = db_service.delete_user(user_id)
        if not success:
            raise HTTPException(status_code=404, detail="用户未找到")
        
        return {"message": "用户删除成功"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"删除用户时出错: {str(e)}")