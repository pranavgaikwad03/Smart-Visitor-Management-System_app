"""
Auth routes: login, register, forgot-password, reset-password.
"""
import uuid
import os
from datetime import datetime, timedelta
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
import bcrypt
from jose import JWTError, jwt

from database import get_db
from models import User, Society
from schemas import (
    RegisterRequest,
    LoginRequest,
    ForgotPasswordRequest,
    ResetPasswordRequest,
    UserResponse,
    AuthSuccessResponse,
    ErrorResponse,
)

router = APIRouter(prefix="/auth", tags=["auth"])
SECRET_KEY = os.getenv("JWT_SECRET_KEY")
if not SECRET_KEY:
    raise RuntimeError("JWT_SECRET_KEY must be set in the environment")
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 60 * 24  # 24 hours
RESET_TOKEN_EXPIRE_MINUTES = 60

# Bcrypt accepts max 72 bytes; truncate to bytes so we never exceed
BCRYPT_MAX_BYTES = 72


def hash_password(password: str) -> str:
    raw = password.encode("utf-8")[:BCRYPT_MAX_BYTES]
    return bcrypt.hashpw(raw, bcrypt.gensalt()).decode("ascii")


def verify_password(plain: str, hashed: str) -> bool:
    raw = plain.encode("utf-8")[:BCRYPT_MAX_BYTES]
    return bcrypt.checkpw(raw, hashed.encode("ascii"))


def create_access_token(data: dict) -> str:
    to_encode = data.copy()
    expire = datetime.utcnow() + timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    to_encode.update({"exp": expire})
    return jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)


def create_password_reset_token(user: User) -> str:
    expire = datetime.utcnow() + timedelta(minutes=RESET_TOKEN_EXPIRE_MINUTES)
    payload = {
        "sub": user.id,
        "email": user.email,
        "purpose": "password_reset",
        "exp": expire,
    }
    return jwt.encode(payload, SECRET_KEY, algorithm=ALGORITHM)


@router.post("/register", response_model=AuthSuccessResponse)
def register(req: RegisterRequest, db: Session = Depends(get_db)):
    try:
        if db.query(User).filter(User.email == req.email).first():
            raise HTTPException(status_code=409, detail="Email already registered")
        society_id = None
        if req.society_code:
            society = db.query(Society).filter(Society.code == req.society_code.upper().strip()).first()
            if not society:
                raise HTTPException(status_code=400, detail="Invalid society code")
            society_id = society.id
        user_id = str(uuid.uuid4())
        # Enforce 72-byte limit before hashing (bcrypt requirement)
        pwd_bytes = req.password.encode("utf-8")[:BCRYPT_MAX_BYTES]
        password_to_hash = pwd_bytes.decode("utf-8", errors="ignore") or "x"
        user = User(
            id=user_id,
            email=req.email,
            hashed_password=hash_password(password_to_hash),
            full_name=req.full_name,
            phone_number=req.phone_number,
            role=req.role,
            society_id=society_id,
            badge_id=req.badge_id,
            flat_id=req.flat_id,
            status="PENDING" if req.role == "GUARD" else "ACTIVE",
            is_super_admin=(req.role == "SUPER_ADMIN"),
            is_society_admin=(req.role == "SOCIETY_ADMIN"),
        )
        db.add(user)
        db.commit()
        db.refresh(user)
        return AuthSuccessResponse(
            message="User registered successfully",
            data={
                "userId": user.id,
                "email": user.email,
                "fullName": user.full_name,
                "role": user.role,
                "emailVerified": user.email_verified,
                "createdAt": user.created_at.isoformat() if user.created_at else None,
            },
        )
    except HTTPException:
        raise
    except Exception as e:
        import traceback
        traceback.print_exc()
        err_msg = str(e).strip()
        raise HTTPException(
            status_code=500,
            detail=f"Database error: {err_msg}" if err_msg else "Database error. Check server logs.",
        )


@router.post("/login", response_model=AuthSuccessResponse)
def login(req: LoginRequest, db: Session = Depends(get_db)):
    user = db.query(User).filter(User.email == req.email).first()
    if not user or not verify_password(req.password, user.hashed_password):
        raise HTTPException(status_code=401, detail="Invalid email or password")
    if user.status != "ACTIVE" and user.role != "SUPER_ADMIN":
        raise HTTPException(status_code=403, detail="Account is disabled or pending")
    user.last_login = datetime.utcnow()
    db.commit()
    token = create_access_token({"sub": user.id, "email": user.email, "role": user.role})
    return AuthSuccessResponse(
        message="Login successful",
        data={
            "token": token,
            "refreshToken": None,
            "expiresIn": ACCESS_TOKEN_EXPIRE_MINUTES * 60,
            "user": {
                "userId": user.id,
                "email": user.email,
                "fullName": user.full_name,
                "role": user.role,
                "societyId": user.society_id,
                "flatId": user.flat_id,
                "emailVerified": user.email_verified,
                "lastLogin": user.last_login.isoformat() if user.last_login else None,
            },
        },
    )


@router.post("/forgot-password", response_model=AuthSuccessResponse)
def forgot_password(req: ForgotPasswordRequest, db: Session = Depends(get_db)):
    user = db.query(User).filter(User.email == req.email).first()
    data = {
        "email": req.email,
        "resetTokenExpiry": (datetime.utcnow() + timedelta(minutes=RESET_TOKEN_EXPIRE_MINUTES)).isoformat(),
    }
    if user:
        # In production this token should be sent by email instead of returned.
        data["resetToken"] = create_password_reset_token(user)
    # Always return success for security (don't reveal if email exists)
    return AuthSuccessResponse(
        message="If the email exists, a password reset link has been sent",
        data=data,
    )


@router.post("/reset-password", response_model=AuthSuccessResponse)
def reset_password(req: ResetPasswordRequest, db: Session = Depends(get_db)):
    if req.new_password != req.confirm_password:
        raise HTTPException(status_code=400, detail="Passwords do not match")
    try:
        payload = jwt.decode(req.token, SECRET_KEY, algorithms=[ALGORITHM])
    except JWTError:
        raise HTTPException(status_code=400, detail="Invalid or expired reset token")
    if payload.get("purpose") != "password_reset":
        raise HTTPException(status_code=400, detail="Invalid reset token")
    user_id = payload.get("sub")
    if not user_id:
        raise HTTPException(status_code=400, detail="Invalid reset token")
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    user.hashed_password = hash_password(req.new_password)
    db.commit()
    return AuthSuccessResponse(
        message="Password reset successfully",
        data={"email": user.email},
    )
