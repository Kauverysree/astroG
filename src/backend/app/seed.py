"""Idempotent seed: plans, roles+permissions, master service catalog, system WhatsApp
templates, and a demo tenant + astrologer. Run:  python -m app.seed

References: 04_DATABASE.md §Seed data, 01_REQUIREMENT.md §4 (service types).
"""
from __future__ import annotations

import asyncio
from datetime import date, timedelta

from sqlalchemy import select

from app.core.security import hash_password
from app.db.session import SessionLocal
from app.models import (
    Plan,
    Role,
    Service,
    Subscription,
    Tenant,
    TenantBranding,
    User,
    WhatsappTemplate,
)

PLANS = [
    ("Basic", 499, 30, 1),
    ("Premium", 999, 30, 5),
    ("Enterprise", 2499, 30, 25),
]
ROLES = [
    ("master_admin", "SaaS platform administrator"),
    ("astrologer", "Tenant owner / super admin"),
    ("assistant", "Restricted operational staff"),
]
ASTROLOGY_SERVICES = [
    ("Jadhagam Reading", "ஜாதகம் பார்த்தல்"), ("Prasannam", "பிரசன்னம்"),
    ("Marriage Matching", "திருமண பொருத்தம்"), ("Numerology", "எண் கணிதம்"),
    ("Vastu Consultation", "வாஸ்து ஆலோசனை"), ("Name Suggestion", "பெயர் பரிந்துரை"),
    ("Muhurtham Consultation", "முகூர்த்தம்"), ("Dosham Analysis", "தோஷ பரிசோதனை"),
    ("Pariharam Consultation", "பரிகார ஆலோசனை"), ("Career Astrology", "தொழில் ஜோதிடம்"),
    ("Nadi Astrology", "நாடி ஜோதிடம்"), ("Palm Reading", "கைரேகை"),
]
POOJA_SERVICES = [
    ("Ganapathy Homam", "கணபதி ஹோமம்"), ("Navagraha Homam", "நவகிரக ஹோமம்"),
    ("Lakshmi Pooja", "லட்சுமி பூஜை"), ("House Warming Pooja", "கிரகப்பிரவேசம்"),
    ("Rahu Ketu Pooja", "ராகு கேது பூஜை"), ("Sathyanarayana Pooja", "சத்யநாராயண பூஜை"),
]
WA_TEMPLATES = [
    ("appointment_confirm", "en", "Dear {name}, your {service} appointment is confirmed on {date} at {time}. Contact: {mobile}."),
    ("appointment_confirm", "ta", "அன்புள்ள {name}, உங்கள் {service} சந்திப்பு {date} அன்று {time} மணிக்கு உறுதி செய்யப்பட்டது."),
    ("payment_reminder", "en", "Dear {name}, pending payment of Rs.{amount} for {service} on {date}. Please pay at your convenience."),
    ("follow_up", "en", "Dear {name}, this is a follow-up for your {service} consultation. Please book your next appointment."),
]


async def _seed() -> None:
    async with SessionLocal() as db:
        # Plans
        plans: dict[str, Plan] = {}
        for name, price, days, maxa in PLANS:
            p = await db.scalar(select(Plan).where(Plan.name == name))
            if not p:
                p = Plan(name=name, price=price, duration_days=days, max_assistants=maxa,
                         features={"appointments": True, "analytics": name != "Basic"})
                db.add(p)
            plans[name] = p
        await db.flush()

        # Roles
        for name, desc in ROLES:
            if not await db.scalar(select(Role).where(Role.name == name)):
                db.add(Role(name=name, description=desc))

        # Master service catalog (tenant_id NULL)
        for name_en, name_ta in ASTROLOGY_SERVICES:
            if not await db.scalar(
                select(Service).where(Service.tenant_id.is_(None), Service.name_en == name_en)
            ):
                db.add(Service(tenant_id=None, name_en=name_en, name_ta=name_ta,
                               category="Astrology", price=500, duration_minutes=30))
        for name_en, name_ta in POOJA_SERVICES:
            if not await db.scalar(
                select(Service).where(Service.tenant_id.is_(None), Service.name_en == name_en)
            ):
                db.add(Service(tenant_id=None, name_en=name_en, name_ta=name_ta,
                               category="Pooja & Homam", price=2500, duration_minutes=90,
                               is_recurring_supported=True))

        # System WhatsApp templates (tenant_id NULL)
        for key, lang, txt in WA_TEMPLATES:
            if not await db.scalar(
                select(WhatsappTemplate).where(
                    WhatsappTemplate.tenant_id.is_(None),
                    WhatsappTemplate.template_key == key,
                    WhatsappTemplate.language == lang,
                )
            ):
                db.add(WhatsappTemplate(tenant_id=None, template_key=key, language=lang,
                                        template_text=txt))

        # Demo tenant + astrologer (login: 9000000001 / astro@123)
        tenant = await db.scalar(select(Tenant).where(Tenant.mobile == "9000000001"))
        if not tenant:
            tenant = Tenant(business_name="Demo Astrology", owner_name="Demo Astrologer",
                            mobile="9000000001", plan_id=plans["Premium"].id,
                            trial_end_date=date.today() + timedelta(days=14))
            db.add(tenant)
            await db.flush()
            db.add(TenantBranding(tenant_id=tenant.id, display_name="Demo Astrology",
                                  primary_color="#FF8800"))
            db.add(Subscription(tenant_id=tenant.id, plan_id=plans["Premium"].id,
                                start_date=date.today(), end_date=date.today() + timedelta(days=30),
                                is_trial=True, status="active", payment_method="trial"))
        if not await db.scalar(select(User).where(User.mobile_number == "9000000001")):
            db.add(User(tenant_id=tenant.id, mobile_number="9000000001",
                        password_hash=hash_password("astro@123"), role="astrologer",
                        full_name="Demo Astrologer", language_pref="ta"))
        # Platform master admin (login: 9999999999 / admin@123, no tenant)
        if not await db.scalar(select(User).where(User.mobile_number == "9999999999")):
            db.add(User(tenant_id=None, mobile_number="9999999999",
                        password_hash=hash_password("admin@123"), role="master_admin",
                        full_name="Platform Admin", language_pref="en"))

        await db.commit()
    print("Seed complete. Demo astrologer 9000000001/astro@123 · admin 9999999999/admin@123")


if __name__ == "__main__":
    asyncio.run(_seed())
