# 07_API.md — REST contract (59 endpoints)

> The authoritative endpoint list (Dev Tracker "FastAPI Endpoints Master"). Base: `/api/v1`.
> Auth = `Authorization: Bearer <access>` unless "Public". Roles enforced per row
> ([`05_BACKEND.md`](05_BACKEND.md)). Shapes are the contract Flutter `freezed` models mirror.

## Conventions
- List endpoints: `?page=1&page_size=20` + filters; return `{items, total, page, page_size}`.
- Errors: `{error:{code,message,details}}`. Tenant derived from JWT, never from payload.
- Datetimes ISO-8601 with offset (Asia/Kolkata). Money as number (2 dp).

## Endpoints
| # | Method | Path | Roles | Module |
|---|--------|------|-------|--------|
| 1 | POST | `/auth/login` | Public | Auth |
| 2 | POST | `/auth/refresh` | refresh token | Auth |
| 3 | POST | `/auth/logout` | all | Auth |
| 4 | POST | `/auth/change-password` | all | Auth |
| 5 | GET | `/admin/tenants` | master_admin | Admin |
| 6 | POST | `/admin/tenants` | master_admin | Admin |
| 7 | PUT | `/admin/tenants/{id}` | master_admin | Admin |
| 8 | GET | `/admin/analytics` | master_admin | Admin |
| 9 | POST | `/admin/announcements` | master_admin | Admin |
| 10 | PUT | `/admin/subscriptions/{id}/approve` | master_admin | Admin |
| 11 | GET | `/dashboard/summary` | astrologer/assistant | Dashboard |
| 12 | GET | `/dashboard/trends` | astrologer | Dashboard |
| 13 | POST | `/appointments` | astrologer/assistant | Appointments |
| 14 | GET | `/appointments` | astrologer/assistant | Appointments |
| 15 | GET | `/appointments/{id}` | astrologer/assistant | Appointments |
| 16 | PUT | `/appointments/{id}` | astrologer/assistant | Appointments |
| 17 | DELETE | `/appointments/{id}` | astrologer/assistant | Appointments |
| 18 | POST | `/appointments/check-conflict` | astrologer/assistant | Appointments |
| 19 | POST | `/appointments/recurring` | astrologer | Appointments |
| 20 | POST | `/customers` | astrologer/assistant | Customers |
| 21 | GET | `/customers` | astrologer/assistant | Customers |
| 22 | GET | `/customers/{id}` | astrologer/assistant | Customers |
| 23 | PUT | `/customers/{id}` | astrologer/assistant | Customers |
| 24 | POST | `/customers/merge` | astrologer | Customers |
| 25 | GET | `/customers/search` | astrologer/assistant | Customers |
| 26 | GET | `/services` | astrologer/assistant | Services |
| 27 | POST | `/services` | astrologer | Services |
| 28 | PUT | `/services/{id}` | astrologer | Services |
| 29 | DELETE | `/services/{id}` | astrologer | Services |
| 30 | GET | `/services/master` | astrologer | Services |
| 31 | GET | `/calendar/month` | astrologer/assistant | Calendar |
| 32 | GET | `/calendar/day` | astrologer/assistant | Calendar |
| 33 | GET | `/payments` | astrologer/assistant | Payments |
| 34 | GET | `/payments/{id}` | astrologer/assistant | Payments |
| 35 | PUT | `/payments/{id}` | astrologer/assistant | Payments |
| 36 | GET | `/payments/export` | astrologer | Payments |
| 37 | POST | `/expenses` | astrologer | Expenses |
| 38 | GET | `/expenses` | astrologer | Expenses |
| 39 | PUT | `/expenses/{id}` | astrologer | Expenses |
| 40 | DELETE | `/expenses/{id}` | astrologer | Expenses |
| 41 | GET | `/whatsapp/templates` | astrologer/assistant | WhatsApp |
| 42 | PUT | `/whatsapp/templates/{key}` | astrologer | WhatsApp |
| 43 | GET | `/analytics/booking-trends` | astrologer | Analytics |
| 44 | GET | `/analytics/revenue` | astrologer | Analytics |
| 45 | GET | `/analytics/services` | astrologer | Analytics |
| 46 | GET | `/analytics/customers` | astrologer | Analytics |
| 47 | GET | `/search` | astrologer/assistant | Search |
| 48 | GET | `/announcements` | astrologer/assistant | Notifications |
| 49 | POST | `/announcements/{id}/read` | astrologer/assistant | Notifications |
| 50 | GET | `/audit-logs` | astrologer | Audit |
| 51 | GET | `/tenant/branding` | astrologer | Branding |
| 52 | PUT | `/tenant/branding` | astrologer | Branding |
| 53 | POST | `/tenant/branding/logo` | astrologer | Branding |
| 54 | GET | `/assistants` | astrologer | Assistants |
| 55 | POST | `/assistants` | astrologer | Assistants |
| 56 | PUT | `/assistants/{id}` | astrologer | Assistants |
| 57 | GET | `/subscription/current` | astrologer | Subscription |
| 58 | GET | `/subscription/plans` | astrologer | Subscription |
| 59 | POST | `/subscription/payment-upload` | astrologer | Subscription |

Also: `GET /health` (Public) for liveness.

## Key payload shapes (examples — full per-module in SPECs)
**POST /auth/login** → `{access_token, refresh_token, user_role, tenant_id, language_pref}`.
**POST /appointments** body `{customer_id, service_id, appointment_type, appointment_datetime,
duration_minutes, advance_amount, payment_mode, notes, private_notes, assigned_to,
follow_up_required, follow_up_date}` → full appointment incl. generated `booking_id`.
**GET /dashboard/summary** → `{today_count, upcoming_appointments[], monthly_revenue,
pending_payment_total, pending_payment_count, top_services[]}`.
**POST /appointments/check-conflict** body `{date,time,duration,exclude_appointment_id}` →
`{conflict_found, conflicting_appointments[]}`.
**POST /customers** → 409 `{error:{code:"DUPLICATE_MOBILE", details:{existing_customer_id}}}`
if mobile already exists in tenant.

## Security applied to every row
JWT validity · tenant match · role check · slowapi throttle · Pydantic input sanitisation. See
[`08_VULNERABILITY.md`](08_VULNERABILITY.md).
