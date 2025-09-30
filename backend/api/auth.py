# This file contains authentication-related API endpoints.
# It handles user login and registration functionality.

from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from datetime import datetime
import uuid
from typing import Optional

from services.database import db_service
from models.user import User

router = APIRouter(prefix="/api/auth")

class LoginRequest(BaseModel):
    username: str
    password: str

class RegisterRequest(BaseModel):
    username: str
    email: str
    password: str

class AuthResponse(BaseModel):
    user_id: str
    username: str
    email: str
    token: str
    created_at: datetime

@router.post("/login", response_model=AuthResponse)
async def login(request: LoginRequest):
    """Handle user login"""
    # Find user by username
    user = db_service.get_user_by_username(request.username)
    
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    
    # Verify password
    if user.password != request.password:
        raise HTTPException(status_code=401, detail="密码错误")
    
    # Return auth response
    return AuthResponse(
        user_id=user.id,
        username=user.username,
        email=user.email,
        token=f"fake-jwt-token-for-{user.username}",
        created_at=datetime.now()
    )

@router.post("/register", response_model=AuthResponse)
async def register(request: RegisterRequest):
    """Handle user registration"""
    # Check if user already exists
    existing_user = db_service.get_user_by_username(request.username)
    if existing_user:
        raise HTTPException(status_code=400, detail="Username already exists")
    
    # Create new user with password
    user_id = str(uuid.uuid4())
    now = datetime.now()
    new_user = User(
        id=user_id,
        username=request.username,
        email=request.email,
        password=request.password,  # In a real app, this should be hashed
        created_at=now,
        updated_at=now,
        subscription_plan="free",
        subscription_expiry=now.replace(year=now.year + 1)  # 1 year from now
    )
    
    # Save user to database
    db_service.create_user(new_user)
    
    # Return auth response
    return AuthResponse(
        user_id=user_id,
        username=request.username,
        email=request.email,
        token=f"fake-jwt-token-for-{request.username}",
        created_at=now
    )