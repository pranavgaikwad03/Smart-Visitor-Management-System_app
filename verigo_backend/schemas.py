"""
Pydantic schemas for request/response validation.
"""
from datetime import datetime
from typing import Optional, List
from pydantic import BaseModel, Field


# ----- Auth -----
# Use str + pattern so emails like user@verigo.test or user@example.com are accepted (EmailStr rejects some TLDs)
_EMAIL_PATTERN = r"^[^@\s]+@[^@\s]+\.[^@\s]+$"

class RegisterRequest(BaseModel):
    email: str = Field(..., min_length=3, max_length=255, pattern=_EMAIL_PATTERN)
    password: str = Field(..., min_length=8)
    full_name: str = Field(..., min_length=2, max_length=100)
    phone_number: Optional[str] = None
    role: str = Field(..., pattern="^(GUARD|RESIDENT|SOCIETY_ADMIN|SUPER_ADMIN)$")
    society_code: Optional[str] = None  # for resident/society admin
    badge_id: Optional[str] = None  # for guard
    flat_id: Optional[str] = None  # for resident


class LoginRequest(BaseModel):
    email: str = Field(..., min_length=3, pattern=_EMAIL_PATTERN)
    password: str
    remember_me: bool = False


class TokenResponse(BaseModel):
    token: str
    refresh_token: Optional[str] = None
    expires_in: int
    token_type: str = "bearer"


class UserResponse(BaseModel):
    user_id: str
    email: str
    full_name: str
    role: str
    society_id: Optional[str] = None
    email_verified: bool = False
    last_login: Optional[datetime] = None
    created_at: Optional[datetime] = None

    class Config:
        from_attributes = True


class AuthSuccessResponse(BaseModel):
    success: bool = True
    message: str
    data: dict


class ForgotPasswordRequest(BaseModel):
    email: str = Field(..., min_length=3, pattern=_EMAIL_PATTERN)


class ResetPasswordRequest(BaseModel):
    token: str
    new_password: str = Field(..., min_length=8)
    confirm_password: str


# ----- Visitor -----
class VisitorCreate(BaseModel):
    full_name: str
    company: Optional[str] = None
    purpose: Optional[str] = None
    host_name: str
    phone_number: Optional[str] = None
    face_image_path: Optional[str] = None
    number_plate: Optional[str] = None
    society_id: str
    resident_id: Optional[str] = None


class VisitorUpdate(BaseModel):
    check_out_time: Optional[datetime] = None
    status: Optional[str] = None


class VisitorResponse(BaseModel):
    id: str
    full_name: str
    company: Optional[str] = None
    purpose: Optional[str] = None
    host_name: str
    phone_number: Optional[str] = None
    check_in_time: datetime
    check_out_time: Optional[datetime] = None
    face_image_path: Optional[str] = None
    number_plate: Optional[str] = None
    status: str
    society_id: str
    resident_id: Optional[str] = None

    class Config:
        from_attributes = True


# ----- Society (admin) -----
class SocietyCreate(BaseModel):
    name: str
    email: str = Field(..., min_length=3, pattern=_EMAIL_PATTERN)
    address: Optional[str] = None
    city: Optional[str] = None
    state: Optional[str] = None
    country: Optional[str] = None
    postal_code: Optional[str] = None
    number_of_units: Optional[int] = None
    number_of_buildings: Optional[int] = None


class SocietyResponse(BaseModel):
    id: str
    name: str
    code: str
    email: str
    status: str
    created_at: Optional[datetime] = None

    class Config:
        from_attributes = True


# ----- User (admin) -----
class UserCreate(BaseModel):
    email: str = Field(..., min_length=3, pattern=_EMAIL_PATTERN)
    full_name: str
    phone_number: Optional[str] = None
    role: str
    society_id: str
    apartment_number: Optional[str] = None
    building_name: Optional[str] = None
    badge_id: Optional[str] = None
    # Optional plain password so Super Admin can generate credentials
    plain_password: Optional[str] = None


class UserListResponse(BaseModel):
    id: str
    email: str
    full_name: str
    role: str
    society_id: Optional[str] = None
    status: str
    created_at: Optional[datetime] = None

    class Config:
        from_attributes = True


class UserStatusUpdate(BaseModel):
    status: str = Field(..., pattern="^(ACTIVE|PENDING|DISABLED)$")


# ----- Generic API response -----
class ErrorResponse(BaseModel):
    success: bool = False
    message: str
    error_code: Optional[str] = None
    errors: Optional[List[dict]] = None


# ----- Push Notifications -----
class DeviceTokenRegisterRequest(BaseModel):
    user_id: str
    token: str = Field(..., min_length=20, max_length=512)
    platform: str = Field(default="unknown", max_length=30)


class InAppNotificationResponse(BaseModel):
    id: str
    user_id: str
    title: str
    message: str
    notification_type: str
    related_entity_id: Optional[str] = None
    is_read: bool
    created_at: datetime
    read_at: Optional[datetime] = None

    class Config:
        from_attributes = True


# ----- API Clients -----
class ApiClientCreateRequest(BaseModel):
    name: str = Field(..., min_length=2, max_length=120)
    role: str = Field(default="API_READ_ONLY", pattern="^(API_READ_ONLY|API_EDITOR|API_ADMIN)$")
    society_id: Optional[str] = None
    expires_at: Optional[datetime] = None


class ApiClientCreateResponse(BaseModel):
    id: str
    name: str
    role: str
    society_id: Optional[str] = None
    expires_at: Optional[datetime] = None
    is_active: bool
    created_at: datetime
    api_key: str


class ApiClientListResponse(BaseModel):
    id: str
    name: str
    role: str
    society_id: Optional[str] = None
    expires_at: Optional[datetime] = None
    is_active: bool
    created_at: datetime
    last_used_at: Optional[datetime] = None

    class Config:
        from_attributes = True
