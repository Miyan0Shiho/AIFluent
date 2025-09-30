# 2025-1-15 23:12:41 [Trae] 创建后端工具模块中的通用工具文件
# 该文件实现了通用的辅助函数

import uuid
from datetime import datetime
from typing import Any, Dict

def generate_id() -> str:
    """
    生成唯一ID
    
    Returns:
        唯一ID字符串
    """
    return str(uuid.uuid4())

def get_current_timestamp() -> datetime:
    """
    获取当前时间戳
    
    Returns:
        当前时间
    """
    return datetime.now()

def sanitize_input(input_str: str, max_length: int = 1000) -> str:
    """
    清理输入字符串
    
    Args:
        input_str: 输入字符串
        max_length: 最大长度
        
    Returns:
        清理后的字符串
    """
    if not isinstance(input_str, str):
        input_str = str(input_str)
    
    # 限制长度
    if len(input_str) > max_length:
        input_str = input_str[:max_length]
    
    # 移除潜在的危险字符（简化版）
    # 在实际应用中，可能需要更复杂的清理逻辑
    dangerous_chars = ['<', '>', '&', '"', "'", '\\']
    for char in dangerous_chars:
        input_str = input_str.replace(char, '')
    
    return input_str.strip()

def format_response(success: bool, data: Any = None, error: str = None) -> Dict[str, Any]:
    """
    格式化API响应
    
    Args:
        success: 是否成功
        data: 响应数据
        error: 错误信息
        
    Returns:
        格式化的响应字典
    """
    response = {"success": success}
    
    if success and data is not None:
        response["data"] = data
    elif not success and error is not None:
        response["error"] = error
    
    return response

def validate_email(email: str) -> bool:
    """
    验证邮箱格式（简化版）
    
    Args:
        email: 邮箱地址
        
    Returns:
        是否有效
    """
    if not isinstance(email, str) or not email:
        return False
    
    # 简单的邮箱格式验证
    return '@' in email and '.' in email.split('@')[-1]