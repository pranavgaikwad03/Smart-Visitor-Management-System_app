"""
Authentication helpers for JWT and API key access.
"""
import hashlib
import os
import secrets
from datetime import datetime
from typing import Optional

from fastapi import Depends, HTTPException, Security
from fastapi.security import APIKeyHeader, HTTPAuthorizationCredentials, HTTPBearer
from jose import JWTError, jwt
from sqlalchemy.orm import Session

from database import get_db
from models import ApiClient, User

SECRET_KEY = os.getenv("JWT_SECRET_KEY")
if not SECRET_KEY:
    raise RuntimeError("JWT_SECRET_KEY must be set in the environment")
ALGORITHM = "HS256"

bearer_scheme = HTTPBearer(auto_error=False)
api_key_scheme = APIKeyHeader(name="x-api-key", auto_error=False)


def hash_api_key(raw_key: str) -> str:
    return hashlib.sha256(raw_key.encode("utf-8")).hexdigest()


def generate_api_key(prefix: str = "vg") -> str:
    return f"{prefix}_{secrets.token_urlsafe(32)}"


def _get_user_from_token(token: str, db: Session) -> Optional[dict]:
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        user_id = payload.get("sub")
        if not user_id:
            return None
        user = db.query(User).filter(User.id == user_id).first()
        if not user or user.status != "ACTIVE":
            return None
        return {
            "principal_type": "user",
            "id": user.id,
            "role": user.role,
            "society_id": user.society_id,
            "email": user.email,
        }
    except JWTError:
        return None


def _get_client_from_key(raw_key: str, db: Session) -> Optional[dict]:
    key_hash = hash_api_key(raw_key)
    client = db.query(ApiClient).filter(ApiClient.api_key_hash == key_hash).first()
    if not client or not client.is_active:
        return None
    if client.expires_at and client.expires_at < datetime.utcnow():
        return None
    client.last_used_at = datetime.utcnow()
    db.commit()
    return {
        "principal_type": "api_client",
        "id": client.id,
        "role": client.role,
        "society_id": client.society_id,
        "name": client.name,
    }


def get_current_principal(
    bearer_credentials: HTTPAuthorizationCredentials | None = Security(bearer_scheme),
    x_api_key: str | None = Security(api_key_scheme),
    db: Session = Depends(get_db),
):
    if bearer_credentials and bearer_credentials.scheme.lower() == "bearer":
        token = bearer_credentials.credentials.strip()
        user_principal = _get_user_from_token(token, db)
        if user_principal:
            return user_principal

    if x_api_key:
        client_principal = _get_client_from_key(x_api_key, db)
        if client_principal:
            return client_principal

    raise HTTPException(status_code=401, detail="Invalid or missing authentication credentials")


def require_roles(*allowed_roles: str):
    def role_dependency(principal: dict = Depends(get_current_principal)):
        if principal["role"] not in allowed_roles:
            raise HTTPException(status_code=403, detail="Insufficient permissions")
        return principal

    return role_dependency
