# 04_DATABASE.md — PostgreSQL schema (single source of truth)

> 20 tables from the Dev Tracker schema sheet. **Modules never redefine columns — they link
> here.** Engine: PostgreSQL 16. All PKs `UUID DEFAULT gen_random_uuid()` unless noted. All
> timestamps `TIMESTAMPTZ`. Migrations via Alembic. Linked by every backend module.

## Conventions
- **Tenant isolation:** every business table carries `tenant_id UUID NOT NULL REFERENCES
  tenants(id)`. Every query adds `WHERE tenant_id = :tenant_id` (enforced by a SQLAlchemy
  session-level filter / dependency). See [`08_VULNERABILITY.md#tenant-leak`](08_VULNERABILITY.md).
- **Soft delete:** business rows use `is_deleted BOOLEAN DEFAULT false`; never hard-delete.
- **Enums:** modelled as `VARCHAR + CHECK` (listed per column) for forward-compatibility.
- **Money:** `DECIMAL(10,2)`. **IDs in URLs:** UUID. **Booking id (human):** `APT-{prefix}-{YYYYMMDD}-{seq}`.

## Tables

### tenants  *(root — every other table references this)*
`id PK` · `business_name VARCHAR(200) NOT NULL` · `owner_name VARCHAR(200)` · `mobile VARCHAR(15) UNIQUE NOT NULL` · `email VARCHAR(200)` · `plan_id UUID FK→plans.id` · `is_active BOOL DEFAULT true` · `is_suspended BOOL DEFAULT false` · `trial_end_date DATE` · `timezone VARCHAR(50) DEFAULT 'Asia/Kolkata'` · `created_at DEFAULT now()`.

### plans
`id PK` · `name VARCHAR(100) NOT NULL` (Basic/Premium/Enterprise) · `price DECIMAL(10,2)` · `duration_days INT` · `max_assistants INT` · `features JSONB` · `is_active BOOL DEFAULT true`.

### subscriptions
`id PK` · `tenant_id FK` · `plan_id FK` · `start_date DATE NOT NULL` · `end_date DATE NOT NULL` · `is_trial BOOL DEFAULT false` · `status VARCHAR(20)` CHECK in (active,expired,suspended) · `payment_method VARCHAR(50)`.

### users  *(astrologers, assistants, master_admin)*
`id PK` · `tenant_id FK` (NULL for master_admin) · `mobile_number VARCHAR(15) NOT NULL` (UNIQUE per tenant) · `password_hash TEXT NOT NULL` · `role VARCHAR(30)` CHECK in (master_admin,astrologer,assistant) · `full_name VARCHAR(200)` · `language_pref VARCHAR(5) DEFAULT 'en'` · `is_active BOOL DEFAULT true` · `last_login` · `created_at DEFAULT now()`. Assistants are just rows with `role='assistant'` — no separate table.

### login_sessions
`id PK` · `user_id FK` · `tenant_id FK` · `device_info JSONB` · `ip_address INET` · `refresh_token_hash VARCHAR(500)` · `created_at` · `expires_at` · `is_active BOOL DEFAULT true`. **Index** `(user_id, is_active)`.

### token_blacklist
`id BIGSERIAL PK` · `token_jti VARCHAR(200) UNIQUE NOT NULL` · `user_id FK` · `blacklisted_at DEFAULT now()` · `expires_at`. **Index** `token_jti`. Daily cleanup job removes expired rows.

### customers
`id PK` · `tenant_id FK` · `name VARCHAR(200) NOT NULL` · `mobile_number VARCHAR(15) NOT NULL` · `alt_mobile VARCHAR(15)` · `address TEXT` · `notes TEXT` · `language_pref VARCHAR(5) DEFAULT 'ta'` · `category VARCHAR(50)` · `last_appointment_id UUID` · `total_appointments INT` (computed) · `is_deleted BOOL DEFAULT false` · `created_at` · `updated_at`. **Index** `(tenant_id, mobile_number)`; **trigram index** on `name`.

### customer_tags
`id PK` · `customer_id FK` · `tenant_id FK` · `tag VARCHAR(50)` CHECK in (VIP,frequent,family,pending_payment,high_value,follow_up) · `added_by FK→users.id` · `added_at DEFAULT now()`.

### services
`id PK` · `tenant_id FK` (**NULL = master catalog entry**) · `master_service_id UUID FK→services.id` (self, for tenant copies) · `name_en VARCHAR(200) NOT NULL` · `name_ta VARCHAR(200)` · `description TEXT` · `category VARCHAR(100)` · `price DECIMAL(10,2)` · `duration_minutes INT` · `is_recurring_supported BOOL DEFAULT false` · `is_active BOOL DEFAULT true` · `is_deleted BOOL DEFAULT false` · `created_at`.

### appointments  *(partition by tenant_id for scale)*
`id PK` · `booking_id VARCHAR(50) UNIQUE NOT NULL` · `tenant_id FK` · `customer_id FK` · `service_id FK` · `appointment_type VARCHAR(50)` CHECK in (offline,phone,home_visit,temple,video,pooja) · `appointment_datetime TIMESTAMPTZ NOT NULL` · `duration_minutes INT` · `status VARCHAR(30)` CHECK in (pending,confirmed,completed,cancelled,rescheduled,follow_up) · `notes TEXT` · `private_notes TEXT` · `payment_status VARCHAR(20)` CHECK in (pending,partial,paid) · `assigned_to FK→users.id` · `created_by FK→users.id` · `updated_by FK→users.id` · `follow_up_required BOOL DEFAULT false` · `follow_up_date DATE` · `is_recurring BOOL DEFAULT false` · `recurring_rule_id FK→recurring_rules.id` · `is_deleted BOOL DEFAULT false` · `created_at` · `updated_at`. **Indexes:** `(tenant_id, appointment_datetime, status)`; `(tenant_id, DATE(appointment_datetime))` partial WHERE not deleted/cancelled (calendar); `(tenant_id, payment_status)`.

### recurring_rules
`id PK` · `tenant_id FK` · `appointment_id FK` (first instance) · `pattern VARCHAR(20)` CHECK in (weekly,biweekly,monthly) · `start_date DATE` · `end_date DATE` · `created_by FK` · `created_at`. Max 52 occurrences per creation.

### payments
`id PK` · `booking_id UUID FK→appointments.id UNIQUE` · `tenant_id FK` · `customer_id FK` · `total_amount DECIMAL(10,2) NOT NULL` · `advance_amount DECIMAL(10,2) DEFAULT 0` · `paid_amount DECIMAL(10,2) DEFAULT 0` · `pending_amount` (computed = total − paid) · `payment_mode VARCHAR(10)` CHECK in (cash,upi) · `payment_date DATE` · `status VARCHAR(20)` CHECK in (pending,partial,paid) · `notes TEXT` · `updated_by FK` · `created_at` · `updated_at`.

### expenses
`id PK` · `tenant_id FK` · `amount DECIMAL(10,2) NOT NULL` · `category VARCHAR(50)` CHECK in (pooja_materials,priest,travel,event,misc) · `description TEXT` · `expense_date DATE NOT NULL` · `created_by FK` · `is_deleted BOOL DEFAULT false` · `created_at`.

### whatsapp_templates
`id PK` · `tenant_id FK` (**NULL = system default**) · `template_key VARCHAR(100) NOT NULL` · `language VARCHAR(5)` CHECK in (ta,en) · `template_text TEXT NOT NULL` (with `{variable}` placeholders) · `is_active BOOL DEFAULT true` · `created_at`.

### announcements
`id PK` · `target_tenant_id UUID` (**NULL = global broadcast**) · `title VARCHAR(300) NOT NULL` · `body TEXT` · `type VARCHAR(30)` CHECK in (feature,festival,maintenance,subscription) · `cta_label VARCHAR(100)` · `cta_action VARCHAR(200)` · `is_active BOOL DEFAULT true` · `valid_from` · `valid_until` · `created_at`. Companion table `announcement_reads(announcement_id, user_id, read_at)`.

### audit_logs  *(PARTITIONED BY MONTH on created_at; high insert volume)*
`id BIGSERIAL PK` · `tenant_id FK` · `user_id FK` · `action_type VARCHAR(20)` CHECK in (CREATE,UPDATE,DELETE,LOGIN,LOGOUT) · `entity_type VARCHAR(50)` (appointment/customer/payment/...) · `entity_id UUID` · `previous_value JSONB` · `new_value JSONB` · `ip_address INET` · `device_info JSONB` · `created_at DEFAULT now()`.

### tenant_branding
`tenant_id UUID PK FK→tenants.id` · `display_name VARCHAR(200)` · `logo_url TEXT` · `primary_color VARCHAR(7)` (hex) · `language_pref VARCHAR(5) DEFAULT 'ta'` · `dark_mode_default BOOL DEFAULT false` · `custom_footer_text TEXT` · `updated_at`.

### roles & permissions *(RBAC seed)*
`roles(id, name, description)` · `permissions(id, resource, action)` · `role_permissions(role_id, permission_id)`. `resource` ∈ {booking,customer,payment,service,...}; `action` ∈ {create,read,update,delete}. Seed 3 roles.

## Migrations
- Alembic, one revision per module (`mNNN_<module>.py`). Foundation revision creates
  tenants→plans→users→sessions→branding; later revisions add domain tables.
- Enable extensions in first migration: `CREATE EXTENSION IF NOT EXISTS pgcrypto;` (uuid) and
  `CREATE EXTENSION IF NOT EXISTS pg_trgm;` (search).
- Partition `audit_logs` and `appointments` (declarative range/list) created with their tables.

## Seed data
3 plans · 3 roles + permissions · master service catalog (24 + 20 from
[`01_REQUIREMENT.md §6`](01_REQUIREMENT.md)) · system WhatsApp templates (ta+en).
