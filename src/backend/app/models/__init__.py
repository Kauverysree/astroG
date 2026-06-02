"""All ORM models (1:1 with docs/project/04_DATABASE.md).

Enums are enforced at the API layer (Pydantic) per 03_TECHNOLOGY rule "no raw SQL"; the schema
doc remains the source of truth for allowed values. Partitioning of appointments/audit_logs is a
documented scale follow-up — created as plain tables for the Phase-1 dev bootstrap.
"""
from __future__ import annotations

import uuid
from datetime import date, datetime

from sqlalchemy import (
    BigInteger,
    Boolean,
    Date,
    DateTime,
    ForeignKey,
    Integer,
    Numeric,
    String,
    Text,
    UniqueConstraint,
    func,
)
from sqlalchemy.dialects.postgresql import INET, JSONB
from sqlalchemy.dialects.postgresql import UUID as PG_UUID
from sqlalchemy.orm import Mapped, mapped_column

from app.db.base import Base, TimestampMixin, UpdatedMixin, uuid_pk

UUID = PG_UUID(as_uuid=True)


# ---------------------------------------------------------------- tenancy ------
class Tenant(Base, TimestampMixin):
    __tablename__ = "tenants"
    id: Mapped[uuid.UUID] = uuid_pk()
    business_name: Mapped[str] = mapped_column(String(200), nullable=False)
    owner_name: Mapped[str | None] = mapped_column(String(200))
    mobile: Mapped[str] = mapped_column(String(15), unique=True, nullable=False)
    email: Mapped[str | None] = mapped_column(String(200))
    plan_id: Mapped[uuid.UUID | None] = mapped_column(UUID, ForeignKey("plans.id"))
    is_active: Mapped[bool] = mapped_column(Boolean, default=True)
    is_suspended: Mapped[bool] = mapped_column(Boolean, default=False)
    trial_end_date: Mapped[date | None] = mapped_column(Date)
    timezone: Mapped[str] = mapped_column(String(50), default="Asia/Kolkata")


class Plan(Base):
    __tablename__ = "plans"
    id: Mapped[uuid.UUID] = uuid_pk()
    name: Mapped[str] = mapped_column(String(100), nullable=False)
    price: Mapped[float | None] = mapped_column(Numeric(10, 2))
    duration_days: Mapped[int | None] = mapped_column(Integer)
    max_assistants: Mapped[int | None] = mapped_column(Integer)
    features: Mapped[dict | None] = mapped_column(JSONB)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True)


class Subscription(Base):
    __tablename__ = "subscriptions"
    id: Mapped[uuid.UUID] = uuid_pk()
    tenant_id: Mapped[uuid.UUID] = mapped_column(UUID, ForeignKey("tenants.id"), index=True)
    plan_id: Mapped[uuid.UUID] = mapped_column(UUID, ForeignKey("plans.id"))
    start_date: Mapped[date] = mapped_column(Date, nullable=False)
    end_date: Mapped[date] = mapped_column(Date, nullable=False)
    is_trial: Mapped[bool] = mapped_column(Boolean, default=False)
    status: Mapped[str] = mapped_column(String(20))  # active|expired|suspended
    payment_method: Mapped[str | None] = mapped_column(String(50))


# ------------------------------------------------------------------- auth ------
class User(Base, TimestampMixin):
    __tablename__ = "users"
    __table_args__ = (UniqueConstraint("tenant_id", "mobile_number", name="uq_user_tenant_mobile"),)
    id: Mapped[uuid.UUID] = uuid_pk()
    tenant_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID, ForeignKey("tenants.id"), index=True
    )  # NULL for master_admin
    mobile_number: Mapped[str] = mapped_column(String(15), nullable=False)
    password_hash: Mapped[str] = mapped_column(Text, nullable=False)
    role: Mapped[str] = mapped_column(String(30))  # master_admin|astrologer|assistant
    full_name: Mapped[str | None] = mapped_column(String(200))
    language_pref: Mapped[str] = mapped_column(String(5), default="en")
    is_active: Mapped[bool] = mapped_column(Boolean, default=True)
    last_login: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))


class LoginSession(Base, TimestampMixin):
    __tablename__ = "login_sessions"
    id: Mapped[uuid.UUID] = uuid_pk()
    user_id: Mapped[uuid.UUID] = mapped_column(UUID, ForeignKey("users.id"), index=True)
    tenant_id: Mapped[uuid.UUID | None] = mapped_column(UUID, ForeignKey("tenants.id"))
    device_info: Mapped[dict | None] = mapped_column(JSONB)
    ip_address: Mapped[str | None] = mapped_column(INET)
    refresh_token_hash: Mapped[str | None] = mapped_column(String(500))
    expires_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, index=True)


class TokenBlacklist(Base):
    __tablename__ = "token_blacklist"
    id: Mapped[int] = mapped_column(BigInteger, primary_key=True, autoincrement=True)
    token_jti: Mapped[str] = mapped_column(String(200), unique=True, nullable=False, index=True)
    user_id: Mapped[uuid.UUID | None] = mapped_column(UUID, ForeignKey("users.id"))
    blacklisted_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
    expires_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))


class Role(Base):
    __tablename__ = "roles"
    id: Mapped[uuid.UUID] = uuid_pk()
    name: Mapped[str] = mapped_column(String(50), unique=True)
    description: Mapped[str | None] = mapped_column(String(200))


class Permission(Base):
    __tablename__ = "permissions"
    id: Mapped[uuid.UUID] = uuid_pk()
    resource: Mapped[str] = mapped_column(String(50))
    action: Mapped[str] = mapped_column(String(20))


class RolePermission(Base):
    __tablename__ = "role_permissions"
    role_id: Mapped[uuid.UUID] = mapped_column(UUID, ForeignKey("roles.id"), primary_key=True)
    permission_id: Mapped[uuid.UUID] = mapped_column(
        UUID, ForeignKey("permissions.id"), primary_key=True
    )


# -------------------------------------------------------------------- crm ------
class Customer(Base, TimestampMixin, UpdatedMixin):
    __tablename__ = "customers"
    __table_args__ = (UniqueConstraint("tenant_id", "mobile_number", name="uq_cust_tenant_mobile"),)
    id: Mapped[uuid.UUID] = uuid_pk()
    tenant_id: Mapped[uuid.UUID] = mapped_column(UUID, ForeignKey("tenants.id"), index=True)
    name: Mapped[str] = mapped_column(String(200), nullable=False)
    mobile_number: Mapped[str] = mapped_column(String(15), nullable=False)
    alt_mobile: Mapped[str | None] = mapped_column(String(15))
    address: Mapped[str | None] = mapped_column(Text)
    notes: Mapped[str | None] = mapped_column(Text)
    language_pref: Mapped[str] = mapped_column(String(5), default="ta")
    category: Mapped[str | None] = mapped_column(String(50))
    last_appointment_id: Mapped[uuid.UUID | None] = mapped_column(UUID)
    total_appointments: Mapped[int] = mapped_column(Integer, default=0)
    is_deleted: Mapped[bool] = mapped_column(Boolean, default=False)


class CustomerTag(Base):
    __tablename__ = "customer_tags"
    id: Mapped[uuid.UUID] = uuid_pk()
    customer_id: Mapped[uuid.UUID] = mapped_column(UUID, ForeignKey("customers.id"), index=True)
    tenant_id: Mapped[uuid.UUID] = mapped_column(UUID, ForeignKey("tenants.id"), index=True)
    tag: Mapped[str] = mapped_column(String(50))
    added_by: Mapped[uuid.UUID | None] = mapped_column(UUID, ForeignKey("users.id"))
    added_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())


class Service(Base, TimestampMixin):
    __tablename__ = "services"
    id: Mapped[uuid.UUID] = uuid_pk()
    tenant_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID, ForeignKey("tenants.id"), index=True
    )  # NULL = master catalog
    master_service_id: Mapped[uuid.UUID | None] = mapped_column(UUID, ForeignKey("services.id"))
    name_en: Mapped[str] = mapped_column(String(200), nullable=False)
    name_ta: Mapped[str | None] = mapped_column(String(200))
    description: Mapped[str | None] = mapped_column(Text)
    category: Mapped[str | None] = mapped_column(String(100))
    price: Mapped[float | None] = mapped_column(Numeric(10, 2))
    duration_minutes: Mapped[int | None] = mapped_column(Integer)
    is_recurring_supported: Mapped[bool] = mapped_column(Boolean, default=False)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True)
    is_deleted: Mapped[bool] = mapped_column(Boolean, default=False)


class Appointment(Base, TimestampMixin, UpdatedMixin):
    __tablename__ = "appointments"
    id: Mapped[uuid.UUID] = uuid_pk()
    booking_id: Mapped[str] = mapped_column(String(50), unique=True, nullable=False)
    tenant_id: Mapped[uuid.UUID] = mapped_column(UUID, ForeignKey("tenants.id"), index=True)
    customer_id: Mapped[uuid.UUID] = mapped_column(UUID, ForeignKey("customers.id"))
    service_id: Mapped[uuid.UUID] = mapped_column(UUID, ForeignKey("services.id"))
    appointment_type: Mapped[str] = mapped_column(String(50))
    appointment_datetime: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, index=True
    )
    duration_minutes: Mapped[int | None] = mapped_column(Integer)
    status: Mapped[str] = mapped_column(String(30), default="pending")
    notes: Mapped[str | None] = mapped_column(Text)
    private_notes: Mapped[str | None] = mapped_column(Text)
    payment_status: Mapped[str] = mapped_column(String(20), default="pending")
    assigned_to: Mapped[uuid.UUID | None] = mapped_column(UUID, ForeignKey("users.id"))
    created_by: Mapped[uuid.UUID | None] = mapped_column(UUID, ForeignKey("users.id"))
    updated_by: Mapped[uuid.UUID | None] = mapped_column(UUID, ForeignKey("users.id"))
    follow_up_required: Mapped[bool] = mapped_column(Boolean, default=False)
    follow_up_date: Mapped[date | None] = mapped_column(Date)
    is_recurring: Mapped[bool] = mapped_column(Boolean, default=False)
    recurring_rule_id: Mapped[uuid.UUID | None] = mapped_column(UUID)
    is_deleted: Mapped[bool] = mapped_column(Boolean, default=False)


class RecurringRule(Base, TimestampMixin):
    __tablename__ = "recurring_rules"
    id: Mapped[uuid.UUID] = uuid_pk()
    tenant_id: Mapped[uuid.UUID] = mapped_column(UUID, ForeignKey("tenants.id"), index=True)
    appointment_id: Mapped[uuid.UUID | None] = mapped_column(UUID, ForeignKey("appointments.id"))
    pattern: Mapped[str] = mapped_column(String(20))  # weekly|biweekly|monthly
    start_date: Mapped[date | None] = mapped_column(Date)
    end_date: Mapped[date | None] = mapped_column(Date)
    created_by: Mapped[uuid.UUID | None] = mapped_column(UUID, ForeignKey("users.id"))


# ---------------------------------------------------------------- finance ------
class Payment(Base, TimestampMixin, UpdatedMixin):
    __tablename__ = "payments"
    id: Mapped[uuid.UUID] = uuid_pk()
    booking_id: Mapped[uuid.UUID] = mapped_column(
        UUID, ForeignKey("appointments.id"), unique=True
    )
    tenant_id: Mapped[uuid.UUID] = mapped_column(UUID, ForeignKey("tenants.id"), index=True)
    customer_id: Mapped[uuid.UUID] = mapped_column(UUID, ForeignKey("customers.id"))
    total_amount: Mapped[float] = mapped_column(Numeric(10, 2), nullable=False)
    advance_amount: Mapped[float] = mapped_column(Numeric(10, 2), default=0)
    paid_amount: Mapped[float] = mapped_column(Numeric(10, 2), default=0)
    payment_mode: Mapped[str | None] = mapped_column(String(10))  # cash|upi
    payment_date: Mapped[date | None] = mapped_column(Date)
    status: Mapped[str] = mapped_column(String(20), default="pending")
    notes: Mapped[str | None] = mapped_column(Text)
    updated_by: Mapped[uuid.UUID | None] = mapped_column(UUID, ForeignKey("users.id"))


class Expense(Base, TimestampMixin):
    __tablename__ = "expenses"
    id: Mapped[uuid.UUID] = uuid_pk()
    tenant_id: Mapped[uuid.UUID] = mapped_column(UUID, ForeignKey("tenants.id"), index=True)
    amount: Mapped[float] = mapped_column(Numeric(10, 2), nullable=False)
    category: Mapped[str] = mapped_column(String(50))
    description: Mapped[str | None] = mapped_column(Text)
    expense_date: Mapped[date] = mapped_column(Date, nullable=False)
    created_by: Mapped[uuid.UUID | None] = mapped_column(UUID, ForeignKey("users.id"))
    is_deleted: Mapped[bool] = mapped_column(Boolean, default=False)


# --------------------------------------------------------------- platform ------
class WhatsappTemplate(Base, TimestampMixin):
    __tablename__ = "whatsapp_templates"
    id: Mapped[uuid.UUID] = uuid_pk()
    tenant_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID, ForeignKey("tenants.id"), index=True
    )  # NULL = system default
    template_key: Mapped[str] = mapped_column(String(100), nullable=False)
    language: Mapped[str] = mapped_column(String(5))  # ta|en
    template_text: Mapped[str] = mapped_column(Text, nullable=False)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True)


class Announcement(Base, TimestampMixin):
    __tablename__ = "announcements"
    id: Mapped[uuid.UUID] = uuid_pk()
    target_tenant_id: Mapped[uuid.UUID | None] = mapped_column(UUID)  # NULL = global
    title: Mapped[str] = mapped_column(String(300), nullable=False)
    body: Mapped[str | None] = mapped_column(Text)
    type: Mapped[str] = mapped_column(String(30))
    cta_label: Mapped[str | None] = mapped_column(String(100))
    cta_action: Mapped[str | None] = mapped_column(String(200))
    is_active: Mapped[bool] = mapped_column(Boolean, default=True)
    valid_from: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    valid_until: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))


class AnnouncementRead(Base):
    __tablename__ = "announcement_reads"
    announcement_id: Mapped[uuid.UUID] = mapped_column(
        UUID, ForeignKey("announcements.id"), primary_key=True
    )
    user_id: Mapped[uuid.UUID] = mapped_column(UUID, ForeignKey("users.id"), primary_key=True)
    read_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())


class AuditLog(Base):
    __tablename__ = "audit_logs"
    id: Mapped[int] = mapped_column(BigInteger, primary_key=True, autoincrement=True)
    tenant_id: Mapped[uuid.UUID | None] = mapped_column(UUID, ForeignKey("tenants.id"), index=True)
    user_id: Mapped[uuid.UUID | None] = mapped_column(UUID, ForeignKey("users.id"))
    action_type: Mapped[str] = mapped_column(String(20))  # CREATE|UPDATE|DELETE|LOGIN|LOGOUT
    entity_type: Mapped[str | None] = mapped_column(String(50))
    entity_id: Mapped[uuid.UUID | None] = mapped_column(UUID)
    previous_value: Mapped[dict | None] = mapped_column(JSONB)
    new_value: Mapped[dict | None] = mapped_column(JSONB)
    ip_address: Mapped[str | None] = mapped_column(INET)
    device_info: Mapped[dict | None] = mapped_column(JSONB)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), index=True
    )


class TenantBranding(Base, UpdatedMixin):
    __tablename__ = "tenant_branding"
    tenant_id: Mapped[uuid.UUID] = mapped_column(
        UUID, ForeignKey("tenants.id"), primary_key=True
    )
    display_name: Mapped[str | None] = mapped_column(String(200))
    logo_url: Mapped[str | None] = mapped_column(Text)
    primary_color: Mapped[str | None] = mapped_column(String(7))
    language_pref: Mapped[str] = mapped_column(String(5), default="ta")
    dark_mode_default: Mapped[bool] = mapped_column(Boolean, default=False)
    custom_footer_text: Mapped[str | None] = mapped_column(Text)


__all__ = [
    "Tenant", "Plan", "Subscription", "User", "LoginSession", "TokenBlacklist", "Role",
    "Permission", "RolePermission", "Customer", "CustomerTag", "Service", "Appointment",
    "RecurringRule", "Payment", "Expense", "WhatsappTemplate", "Announcement",
    "AnnouncementRead", "AuditLog", "TenantBranding",
]
