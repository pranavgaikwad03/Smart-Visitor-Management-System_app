"""
SQLAlchemy ORM models for VeriGo.
"""
from datetime import datetime
from sqlalchemy import Column, String, DateTime, ForeignKey, Text, Boolean, Integer
from sqlalchemy.orm import relationship
from database import Base


class Society(Base):
    __tablename__ = "societies"

    id = Column(String(36), primary_key=True, index=True)
    name = Column(String(255), nullable=False)
    code = Column(String(20), unique=True, nullable=False, index=True)
    email = Column(String(255), nullable=False)
    address = Column(Text, nullable=True)
    city = Column(String(100), nullable=True)
    state = Column(String(100), nullable=True)
    country = Column(String(100), nullable=True)
    postal_code = Column(String(20), nullable=True)
    status = Column(String(20), default="ACTIVE")
    number_of_units = Column(Integer, nullable=True)
    number_of_buildings = Column(Integer, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)

    users = relationship("User", back_populates="society")
    visitors = relationship("Visitor", back_populates="society")


class User(Base):
    __tablename__ = "users"

    id = Column(String(36), primary_key=True, index=True)
    email = Column(String(255), unique=True, nullable=False, index=True)
    hashed_password = Column(String(255), nullable=False)
    full_name = Column(String(255), nullable=False)
    phone_number = Column(String(50), nullable=True)
    role = Column(String(30), nullable=False)  # GUARD, RESIDENT, SOCIETY_ADMIN, SUPER_ADMIN
    status = Column(String(20), default="ACTIVE")
    society_id = Column(String(36), ForeignKey("societies.id"), nullable=True)
    flat_id = Column(String(50), nullable=True)
    apartment_number = Column(String(50), nullable=True)
    building_name = Column(String(100), nullable=True)
    badge_id = Column(String(50), nullable=True)
    is_super_admin = Column(Boolean, default=False)
    is_society_admin = Column(Boolean, default=False)
    email_verified = Column(Boolean, default=False)
    last_login = Column(DateTime, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)

    society = relationship("Society", back_populates="users")
    device_tokens = relationship("DeviceToken", back_populates="user")


class Visitor(Base):
    __tablename__ = "visitors"

    id = Column(String(36), primary_key=True, index=True)
    full_name = Column(String(255), nullable=False)
    company = Column(String(255), nullable=True)
    purpose = Column(String(255), nullable=True)
    host_name = Column(String(255), nullable=False)
    phone_number = Column(String(50), nullable=True)
    check_in_time = Column(DateTime, nullable=False)
    check_out_time = Column(DateTime, nullable=True)
    face_image_path = Column(String(500), nullable=True)
    number_plate = Column(String(50), nullable=True)
    status = Column(String(20), default="active")  # active, checked_out
    society_id = Column(String(36), ForeignKey("societies.id"), nullable=False)
    resident_id = Column(String(36), ForeignKey("users.id"), nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)

    society = relationship("Society", back_populates="visitors")


class InAppNotification(Base):
    __tablename__ = "in_app_notifications"

    id = Column(String(36), primary_key=True, index=True)
    user_id = Column(String(36), ForeignKey("users.id"), nullable=False, index=True)
    title = Column(String(255), nullable=False)
    message = Column(Text, nullable=False)
    notification_type = Column(String(50), nullable=False, default="general")
    related_entity_id = Column(String(36), nullable=True)
    is_read = Column(Boolean, default=False, nullable=False)
    created_at = Column(DateTime, default=datetime.utcnow, nullable=False)
    read_at = Column(DateTime, nullable=True)


class DeviceToken(Base):
    __tablename__ = "device_tokens"

    id = Column(String(36), primary_key=True, index=True)
    user_id = Column(String(36), ForeignKey("users.id"), nullable=False, index=True)
    token = Column(String(512), unique=True, nullable=False, index=True)
    platform = Column(String(30), nullable=False, default="unknown")
    is_active = Column(Boolean, default=True, nullable=False)
    created_at = Column(DateTime, default=datetime.utcnow, nullable=False)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow, nullable=False)

    user = relationship("User", back_populates="device_tokens")


class ApiClient(Base):
    __tablename__ = "api_clients"

    id = Column(String(36), primary_key=True, index=True)
    name = Column(String(120), nullable=False)
    api_key_hash = Column(String(64), unique=True, nullable=False, index=True)
    role = Column(String(30), nullable=False, default="API_READ_ONLY")
    society_id = Column(String(36), ForeignKey("societies.id"), nullable=True, index=True)
    is_active = Column(Boolean, default=True, nullable=False)
    expires_at = Column(DateTime, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow, nullable=False)
    last_used_at = Column(DateTime, nullable=True)

    society = relationship("Society")
