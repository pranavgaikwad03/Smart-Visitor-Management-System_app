"""
Resident routes: my visitors and in-app notifications.
"""
from datetime import datetime
from typing import Optional
from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session

from database import get_db
from models import Visitor, InAppNotification
from schemas import VisitorResponse, InAppNotificationResponse
from security import require_roles

router = APIRouter(prefix="/resident", tags=["resident"])


def _resident_scope(principal: dict, resident_id: Optional[str]) -> str:
    if principal["role"] == "RESIDENT":
        return principal["id"]
    if not resident_id:
        raise HTTPException(status_code=400, detail="resident_id is required")
    return resident_id


@router.get("/visitors", response_model=list[VisitorResponse])
def my_visitors(
    resident_id: Optional[str] = Query(None, description="Resident user ID"),
    principal: dict = Depends(require_roles("RESIDENT", "SOCIETY_ADMIN", "SUPER_ADMIN", "API_READ_ONLY", "API_EDITOR", "API_ADMIN")),
    db: Session = Depends(get_db),
):
    """List visitors for a specific resident, ordered by check-in time descending."""
    scoped_resident_id = _resident_scope(principal, resident_id)
    return (
        db.query(Visitor)
        .filter(Visitor.resident_id == scoped_resident_id)
        .order_by(Visitor.check_in_time.desc())
        .all()
    )


@router.get("/visitors/{visitor_id}", response_model=VisitorResponse)
def get_visitor(
    visitor_id: str,
    resident_id: Optional[str] = Query(None, description="Resident user ID"),
    principal: dict = Depends(require_roles("RESIDENT", "SOCIETY_ADMIN", "SUPER_ADMIN", "API_READ_ONLY", "API_EDITOR", "API_ADMIN")),
    db: Session = Depends(get_db),
):
    """Get one visitor by ID (only if belonging to this resident)."""
    scoped_resident_id = _resident_scope(principal, resident_id)
    visitor = (
        db.query(Visitor)
        .filter(Visitor.id == visitor_id, Visitor.resident_id == scoped_resident_id)
        .first()
    )
    if not visitor:
        raise HTTPException(status_code=404, detail="Visitor not found")
    return visitor


@router.get("/notifications", response_model=list[InAppNotificationResponse])
def list_notifications(
    resident_id: Optional[str] = Query(None, description="Resident user ID"),
    unread_only: bool = Query(False, description="Return only unread notifications"),
    principal: dict = Depends(require_roles("RESIDENT", "SOCIETY_ADMIN", "SUPER_ADMIN", "API_READ_ONLY", "API_EDITOR", "API_ADMIN")),
    db: Session = Depends(get_db),
):
    scoped_resident_id = _resident_scope(principal, resident_id)
    q = db.query(InAppNotification).filter(InAppNotification.user_id == scoped_resident_id)
    if unread_only:
        q = q.filter(InAppNotification.is_read.is_(False))
    return q.order_by(InAppNotification.created_at.desc()).all()


@router.patch("/notifications/{notification_id}/read")
def mark_notification_read(
    notification_id: str,
    resident_id: Optional[str] = Query(None, description="Resident user ID"),
    principal: dict = Depends(require_roles("RESIDENT", "SOCIETY_ADMIN", "SUPER_ADMIN", "API_EDITOR", "API_ADMIN")),
    db: Session = Depends(get_db),
):
    scoped_resident_id = _resident_scope(principal, resident_id)
    row = (
        db.query(InAppNotification)
        .filter(
            InAppNotification.id == notification_id,
            InAppNotification.user_id == scoped_resident_id,
        )
        .first()
    )
    if not row:
        raise HTTPException(status_code=404, detail="Notification not found")
    if not row.is_read:
        row.is_read = True
        row.read_at = datetime.utcnow()
        db.commit()
    return {"success": True, "message": "Notification marked as read"}


@router.patch("/notifications/read-all")
def mark_all_notifications_read(
    resident_id: Optional[str] = Query(None, description="Resident user ID"),
    principal: dict = Depends(require_roles("RESIDENT", "SOCIETY_ADMIN", "SUPER_ADMIN", "API_EDITOR", "API_ADMIN")),
    db: Session = Depends(get_db),
):
    scoped_resident_id = _resident_scope(principal, resident_id)
    rows = (
        db.query(InAppNotification)
        .filter(
            InAppNotification.user_id == scoped_resident_id,
            InAppNotification.is_read.is_(False),
        )
        .all()
    )
    now = datetime.utcnow()
    for row in rows:
        row.is_read = True
        row.read_at = now
    db.commit()
    return {"success": True, "message": f"{len(rows)} notifications marked as read"}
