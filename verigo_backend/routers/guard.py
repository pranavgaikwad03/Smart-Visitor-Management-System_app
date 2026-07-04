"""
Guard routes: visitors (list, check-in, check-out).
"""
import uuid
from datetime import datetime
from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session

from database import get_db
from models import Visitor
from notifications import create_in_app_notification
from schemas import VisitorCreate, VisitorResponse, VisitorUpdate
from security import require_roles

router = APIRouter(prefix="/guard", tags=["guard"])


def _ensure_society_access(principal: dict, society_id: str) -> None:
    if principal["role"] in {"GUARD", "SOCIETY_ADMIN"} and principal.get("society_id") != society_id:
        raise HTTPException(status_code=403, detail="Cannot access another society")


@router.get("/visitors", response_model=list[VisitorResponse])
def list_visitors(
    society_id: str = Query(..., description="Society ID"),
    principal: dict = Depends(require_roles("GUARD", "SOCIETY_ADMIN", "SUPER_ADMIN", "API_READ_ONLY", "API_EDITOR", "API_ADMIN")),
    db: Session = Depends(get_db),
):
    """List visitors for a society (guard view), ordered by check-in time descending."""
    _ensure_society_access(principal, society_id)
    q = db.query(Visitor).filter(Visitor.society_id == society_id).order_by(Visitor.check_in_time.desc())
    return q.all()


@router.post("/visitors", response_model=VisitorResponse)
def check_in_visitor(
    body: VisitorCreate,
    principal: dict = Depends(require_roles("GUARD", "SOCIETY_ADMIN", "SUPER_ADMIN", "API_EDITOR", "API_ADMIN")),
    db: Session = Depends(get_db),
):
    """Check in a new visitor."""
    _ensure_society_access(principal, body.society_id)
    visitor_id = str(uuid.uuid4())
    visitor = Visitor(
        id=visitor_id,
        full_name=body.full_name,
        company=body.company,
        purpose=body.purpose,
        host_name=body.host_name,
        phone_number=body.phone_number,
        check_in_time=datetime.utcnow(),
        face_image_path=body.face_image_path,
        number_plate=body.number_plate,
        society_id=body.society_id,
        resident_id=body.resident_id,
        status="active",
    )
    db.add(visitor)
    db.commit()
    db.refresh(visitor)
    if visitor.resident_id:
        create_in_app_notification(
            db=db,
            user_id=visitor.resident_id,
            title="Visitor arrived",
            message=f"{visitor.full_name} checked in at your gate.",
            notification_type="visitor_check_in",
            related_entity_id=visitor.id,
        )
    return visitor


@router.patch("/visitors/{visitor_id}", response_model=VisitorResponse)
def check_out_visitor(
    visitor_id: str,
    principal: dict = Depends(require_roles("GUARD", "SOCIETY_ADMIN", "SUPER_ADMIN", "API_EDITOR", "API_ADMIN")),
    db: Session = Depends(get_db),
):
    """Check out a visitor (set check_out_time and status)."""
    visitor = db.query(Visitor).filter(Visitor.id == visitor_id).first()
    if not visitor:
        raise HTTPException(status_code=404, detail="Visitor not found")
    _ensure_society_access(principal, visitor.society_id)
    visitor.check_out_time = datetime.utcnow()
    visitor.status = "checked_out"
    db.commit()
    db.refresh(visitor)
    if visitor.resident_id:
        create_in_app_notification(
            db=db,
            user_id=visitor.resident_id,
            title="Visitor checked out",
            message=f"{visitor.full_name} has checked out.",
            notification_type="visitor_check_out",
            related_entity_id=visitor.id,
        )
    return visitor


@router.get("/visitors/active", response_model=list[VisitorResponse])
def list_active_visitors(
    society_id: str = Query(..., description="Society ID"),
    principal: dict = Depends(require_roles("GUARD", "SOCIETY_ADMIN", "SUPER_ADMIN", "API_READ_ONLY", "API_EDITOR", "API_ADMIN")),
    db: Session = Depends(get_db),
):
    """List only active (not checked out) visitors."""
    _ensure_society_access(principal, society_id)
    return (
        db.query(Visitor)
        .filter(Visitor.society_id == society_id, Visitor.status == "active")
        .order_by(Visitor.check_in_time.desc())
        .all()
    )
