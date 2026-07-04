"""
API client management routes for partner/backend access.
"""
import uuid
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from database import get_db
from models import ApiClient
from schemas import (
    ApiClientCreateRequest,
    ApiClientCreateResponse,
    ApiClientListResponse,
)
from security import generate_api_key, hash_api_key, require_roles

router = APIRouter(prefix="/api-access", tags=["api-access"])


@router.post("/clients", response_model=ApiClientCreateResponse)
def create_api_client(
    body: ApiClientCreateRequest,
    _: dict = Depends(require_roles("SUPER_ADMIN", "SOCIETY_ADMIN", "API_ADMIN")),
    db: Session = Depends(get_db),
):
    raw_key = generate_api_key()
    client = ApiClient(
        id=str(uuid.uuid4()),
        name=body.name,
        api_key_hash=hash_api_key(raw_key),
        role=body.role,
        society_id=body.society_id,
        expires_at=body.expires_at,
        is_active=True,
    )
    db.add(client)
    db.commit()
    db.refresh(client)
    return ApiClientCreateResponse(
        id=client.id,
        name=client.name,
        role=client.role,
        society_id=client.society_id,
        expires_at=client.expires_at,
        is_active=client.is_active,
        created_at=client.created_at,
        api_key=raw_key,
    )


@router.get("/clients", response_model=list[ApiClientListResponse])
def list_api_clients(
    _: dict = Depends(require_roles("SUPER_ADMIN", "SOCIETY_ADMIN", "API_ADMIN")),
    db: Session = Depends(get_db),
):
    return db.query(ApiClient).order_by(ApiClient.created_at.desc()).all()


@router.patch("/clients/{client_id}/revoke")
def revoke_api_client(
    client_id: str,
    _: dict = Depends(require_roles("SUPER_ADMIN", "SOCIETY_ADMIN", "API_ADMIN")),
    db: Session = Depends(get_db),
):
    client = db.query(ApiClient).filter(ApiClient.id == client_id).first()
    if not client:
        raise HTTPException(status_code=404, detail="API client not found")
    client.is_active = False
    db.commit()
    return {"success": True, "message": "API client revoked"}
