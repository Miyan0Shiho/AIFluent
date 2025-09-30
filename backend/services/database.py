# 2025-1-15 23:12:41 [Trae] 创建后端数据库服务文件
# 该文件实现了数据库操作服务

from typing import Dict, List, Optional, Any
from models.user import User
from models.session import ChatSession
from models.message import Message
from datetime import datetime
import json
import os

class DatabaseService:
    """数据库服务类，用于管理数据存储和检索"""
    
    def __init__(self, db_path: str = "./db.json"):
        """初始化数据库服务"""
        self.db_path = db_path
        self.data = self._load_data()
    
    def _load_data(self) -> Dict[str, Any]:
        """
        从文件加载数据
        
        Returns:
            数据字典
        """
        if os.path.exists(self.db_path):
            with open(self.db_path, 'r') as f:
                return json.load(f)
        else:
            # 初始化默认数据结构
            return {
                "users": {},
                "sessions": {},
                "messages": {}
            }
    
    def _save_data(self) -> None:
        """保存数据到文件"""
        with open(self.db_path, 'w') as f:
            json.dump(self.data, f, indent=2, default=str)
    
    # 用户相关操作
    def create_user(self, user: User) -> User:
        """
        创建用户
        
        Args:
            user: 用户对象
            
        Returns:
            创建的用户对象
        """
        self.data["users"][user.id] = user.dict()
        self._save_data()
        return user
    
    def get_user(self, user_id: str) -> Optional[User]:
        """
        获取用户信息
        
        Args:
            user_id: 用户ID
            
        Returns:
            用户对象或None
        """
        user_data = self.data["users"].get(user_id)
        if user_data:
            return User(**user_data)
        return None
    
    def get_user_by_username(self, username: str) -> Optional[User]:
        """
        根据用户名获取用户信息
        
        Args:
            username: 用户名
            
        Returns:
            用户对象或None
        """
        for user_data in self.data["users"].values():
            if user_data.get("username") == username:
                return User(**user_data)
        return None
    
    def update_user(self, user_id: str, user_data: dict) -> Optional[User]:
        """
        更新用户信息
        
        Args:
            user_id: 用户ID
            user_data: 更新的用户数据
            
        Returns:
            更新后的用户对象或None
        """
        if user_id in self.data["users"]:
            # 更新更新时间
            user_data["updated_at"] = datetime.now().isoformat()
            self.data["users"][user_id].update(user_data)
            self._save_data()
            return User(**self.data["users"][user_id])
        return None
    
    def delete_user(self, user_id: str) -> bool:
        """
        删除用户
        
        Args:
            user_id: 用户ID
            
        Returns:
            删除是否成功
        """
        if user_id in self.data["users"]:
            del self.data["users"][user_id]
            self._save_data()
            return True
        return False
    
    # 会话相关操作
    def create_session(self, session: ChatSession) -> ChatSession:
        """
        创建会话
        
        Args:
            session: 会话对象
            
        Returns:
            创建的会话对象
        """
        self.data["sessions"][session.id] = session.dict()
        self._save_data()
        return session
    
    def get_session(self, session_id: str) -> Optional[ChatSession]:
        """
        获取会话信息
        
        Args:
            session_id: 会话ID
            
        Returns:
            会话对象或None
        """
        session_data = self.data["sessions"].get(session_id)
        if session_data:
            return ChatSession(**session_data)
        return None
    
    def get_user_sessions(self, user_id: str) -> List[ChatSession]:
        """
        获取用户的所有会话
        
        Args:
            user_id: 用户ID
            
        Returns:
            会话对象列表
        """
        sessions = []
        for session_data in self.data["sessions"].values():
            if session_data["user_id"] == user_id:
                sessions.append(ChatSession(**session_data))
        return sessions
    
    def update_session(self, session_id: str, session_data: dict) -> Optional[ChatSession]:
        """
        更新会话信息
        
        Args:
            session_id: 会话ID
            session_data: 更新的会话数据
            
        Returns:
            更新后的会话对象或None
        """
        if session_id in self.data["sessions"]:
            # 更新更新时间
            session_data["updated_at"] = datetime.now().isoformat()
            self.data["sessions"][session_id].update(session_data)
            self._save_data()
            return ChatSession(**self.data["sessions"][session_id])
        return None
    
    def delete_session(self, session_id: str) -> bool:
        """
        删除会话
        
        Args:
            session_id: 会话ID
            
        Returns:
            删除是否成功
        """
        if session_id in self.data["sessions"]:
            # 同时删除会话中的所有消息
            session = self.data["sessions"][session_id]
            for message_id in session["message_ids"]:
                if message_id in self.data["messages"]:
                    del self.data["messages"][message_id]
            
            del self.data["sessions"][session_id]
            self._save_data()
            return True
        return False
    
    # 消息相关操作
    def create_message(self, message: Message) -> Message:
        """
        创建消息
        
        Args:
            message: 消息对象
            
        Returns:
            创建的消息对象
        """
        self.data["messages"][message.id] = message.dict()
        self._save_data()
        return message
    
    def get_message(self, message_id: str) -> Optional[Message]:
        """
        获取消息
        
        Args:
            message_id: 消息ID
            
        Returns:
            消息对象或None
        """
        message_data = self.data["messages"].get(message_id)
        if message_data:
            return Message(**message_data)
        return None
    
    def get_session_messages(self, session_id: str) -> List[Message]:
        """
        获取会话中的所有消息
        
        Args:
            session_id: 会话ID
            
        Returns:
            消息对象列表
        """
        # 先获取会话以获得消息ID列表
        session = self.get_session(session_id)
        if not session:
            return []
        
        messages = []
        for message_id in session.message_ids:
            message = self.get_message(message_id)
            if message:
                messages.append(message)
        
        return messages
    
    def update_message(self, message_id: str, message_data: dict) -> Optional[Message]:
        """
        更新消息
        
        Args:
            message_id: 消息ID
            message_data: 更新的消息数据
            
        Returns:
            更新后的消息对象或None
        """
        if message_id in self.data["messages"]:
            self.data["messages"][message_id].update(message_data)
            self._save_data()
            return Message(**self.data["messages"][message_id])
        return None
    
    def delete_message(self, message_id: str) -> bool:
        """
        删除消息
        
        Args:
            message_id: 消息ID
            
        Returns:
            删除是否成功
        """
        if message_id in self.data["messages"]:
            del self.data["messages"][message_id]
            self._save_data()
            return True
        return False

# 创建数据库服务实例
db_service = DatabaseService()