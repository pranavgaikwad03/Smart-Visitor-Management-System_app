"""
Admin routes: societies, users (society admin + super admin).
"""
import uuid
from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session

from database import get_db
from models import Society, User, Visitor
from routers.auth import hash_password
from schemas import (
    SocietyCreate,
    SocietyResponse,
    UserCreate,
    UserListResponse,
    UserStatusUpdate,
    VisitorResponse,
)
from security import require_roles

router = APIRouter(prefix="/admin", tags=["admin"])


def _society_code(name: str) -> str:
    cleaned = "".join(c for c in name.upper() if c.isalnum())[:5] or "VERIGO"
    return f"{cleaned}-{str(uuid.uuid4())[:4]}"


def _ensure_admin_society_access(principal: dict, society_id: str | None) -> str | None:
    if principal["role"] == "SOCIETY_ADMIN":
        principal_society_id = principal.get("society_id")
        if society_id and society_id != principal_society_id:
            raise HTTPException(status_code=403, detail="Cannot access another society")
        return principal_society_id
    return society_id


# ----- Societies (Super Admin) -----
@router.get("/societies", response_model=list[SocietyResponse])
def list_societies(
    principal: dict = Depends(require_roles("SUPER_ADMIN", "SOCIETY_ADMIN", "API_READ_ONLY", "API_EDITOR", "API_ADMIN")),
    db: Session = Depends(get_db),
):
    q = db.query(Society)
    if principal["role"] == "SOCIETY_ADMIN":
        q = q.filter(Society.id == principal.get("society_id"))
    return q.order_by(Society.name).all()


@router.post("/societies", response_model=SocietyResponse)
def create_society(
    body: SocietyCreate,
    _: dict = Depends(require_roles("SUPER_ADMIN", "API_ADMIN")),
    db: Session = Depends(get_db),
):
    code = _society_code(body.name)
    society = Society(
        id=str(uuid.uuid4()),
        name=body.name,
        code=code,
        email=body.email,
        address=body.address,
        city=body.city,
        state=body.state,
        country=body.country,
        postal_code=body.postal_code,
        number_of_units=body.number_of_units,
        number_of_buildings=body.number_of_buildings,
        status="ACTIVE",
    )
    db.add(society)
    db.commit()
    db.refresh(society)
    return society


@router.delete("/societies/{society_id}")
def delete_society(
    society_id: str,
    _: dict = Depends(require_roles("SUPER_ADMIN", "API_ADMIN")),
    db: Session = Depends(get_db),
):
    society = db.query(Society).filter(Society.id == society_id).first()
    if not society:
        raise HTTPException(status_code=404, detail="Society not found")
    db.delete(society)
    db.commit()
    return {"success": True, "message": "Society deleted"}


# ----- Users (Society Admin / Super Admin) -----
@router.get("/users", response_model=list[UserListResponse])
def list_users(
    society_id: str | None = Query(None, description="Filter by society"),
    role: str | None = Query(None, description="Filter by role"),
    principal: dict = Depends(require_roles("SUPER_ADMIN", "SOCIETY_ADMIN", "API_READ_ONLY", "API_EDITOR", "API_ADMIN")),
    db: Session = Depends(get_db),
):
    society_id = _ensure_admin_society_access(principal, society_id)
    q = db.query(User)
    if society_id:
        q = q.filter(User.society_id == society_id)
    if role:
        q = q.filter(User.role == role)
    return q.order_by(User.created_at.desc()).all()


@router.post("/users", response_model=UserListResponse)
def create_user(
    body: UserCreate,
    principal: dict = Depends(require_roles("SUPER_ADMIN", "SOCIETY_ADMIN", "API_EDITOR", "API_ADMIN")),
    db: Session = Depends(get_db),
):
    _ensure_admin_society_access(principal, body.society_id)
    if principal["role"] == "SOCIETY_ADMIN" and body.role == "SUPER_ADMIN":
        raise HTTPException(status_code=403, detail="Society admins cannot create super admins")
    if db.query(User).filter(User.email == body.email).first():
        raise HTTPException(status_code=409, detail="Email already registered")
    # Temporary password; replaced by plain_password when provided (invite flow).
    temp_password = "ChangeMe123!"
    password_to_hash = body.plain_password or temp_password
    # Users created by admin are approved immediately so they can login.
    user = User(
        id=str(uuid.uuid4()),
        email=body.email,
        hashed_password=hash_password(password_to_hash),
        full_name=body.full_name,
        phone_number=body.phone_number,
        role=body.role,
        society_id=body.society_id,
        apartment_number=body.apartment_number,
        building_name=body.building_name,
        badge_id=body.badge_id,
        status="ACTIVE",
        is_society_admin=(body.role == "SOCIETY_ADMIN"),
    )
    db.add(user)
    db.commit()
    db.refresh(user)
    return user


@router.patch("/users/{user_id}", response_model=UserListResponse)
def update_user_status(
    user_id: str,
    body: UserStatusUpdate,
    principal: dict = Depends(require_roles("SUPER_ADMIN", "SOCIETY_ADMIN", "API_EDITOR", "API_ADMIN")),
    db: Session = Depends(get_db),
):
    """Update user status (e.g. ACTIVE to allow login, PENDING/DISABLED to block)."""
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    _ensure_admin_society_access(principal, user.society_id)
    user.status = body.status
    db.commit()
    db.refresh(user)
    return user


@router.delete("/users/{user_id}")
def delete_user(
    user_id: str,
    principal: dict = Depends(require_roles("SUPER_ADMIN", "SOCIETY_ADMIN", "API_ADMIN")),
    db: Session = Depends(get_db),
):
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    _ensure_admin_society_access(principal, user.society_id)
    db.delete(user)
    db.commit()
    return {"success": True, "message": "User deleted"}


# ----- Visitors (Society Admin: list, check-out, delete) -----
@router.get("/visitors", response_model=list[VisitorResponse])
def list_visitors_admin(
    society_id: str = Query(..., description="Society ID"),
    principal: dict = Depends(require_roles("SUPER_ADMIN", "SOCIETY_ADMIN", "API_READ_ONLY", "API_EDITOR", "API_ADMIN")),
    db: Session = Depends(get_db),
):
    _ensure_admin_society_access(principal, society_id)
    return (
        db.query(Visitor)
        .filter(Visitor.society_id == society_id)
        .order_by(Visitor.check_in_time.desc())
        .all()
    )


@router.patch("/visitors/{visitor_id}/check-out", response_model=VisitorResponse)
def admin_check_out_visitor(
    visitor_id: str,
    principal: dict = Depends(require_roles("SUPER_ADMIN", "SOCIETY_ADMIN", "API_EDITOR", "API_ADMIN")),
    db: Session = Depends(get_db),
):
    visitor = db.query(Visitor).filter(Visitor.id == visitor_id).first()
    if not visitor:
        raise HTTPException(status_code=404, detail="Visitor not found")
    _ensure_admin_society_access(principal, visitor.society_id)
    from datetime import datetime
    visitor.check_out_time = datetime.utcnow()
    visitor.status = "checked_out"
    db.commit()
    db.refresh(visitor)
    return visitor


@router.delete("/visitors/{visitor_id}")
def delete_visitor(
    visitor_id: str,
    principal: dict = Depends(require_roles("SUPER_ADMIN", "SOCIETY_ADMIN", "API_ADMIN")),
    db: Session = Depends(get_db),
):
    visitor = db.query(Visitor).filter(Visitor.id == visitor_id).first()
    if not visitor:
        raise HTTPException(status_code=404, detail="Visitor not found")
    _ensure_admin_society_access(principal, visitor.society_id)
    db.delete(visitor)
    db.commit()
    return {"success": True, "message": "Visitor deleted"}
