"""Application configuration (pydantic-settings). See docs/project/02_ENVIRONMENT.md."""
from __future__ import annotations

from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8", extra="ignore")

    # Core
    env: str = "dev"
    database_url: str = "postgresql+asyncpg://astro:astro@localhost:5432/astrog"
    redis_url: str = "redis://localhost:6379/0"
    default_tz: str = "Asia/Kolkata"
    cors_origins: str = "*"

    # Auth / JWT (RS256)
    jwt_private_key_path: str = "./keys/jwt_rs256_private.pem"
    jwt_public_key_path: str = "./keys/jwt_rs256_public.pem"
    access_token_min: int = 15
    refresh_token_days: int = 7

    # Subscription
    razorpay_key_id: str = ""
    razorpay_key_secret: str = ""

    @property
    def is_dev(self) -> bool:
        return self.env.lower() in {"dev", "development", "local", "test"}

    @property
    def cors_list(self) -> list[str]:
        return [o.strip() for o in self.cors_origins.split(",") if o.strip()]


@lru_cache
def get_settings() -> Settings:
    return Settings()


settings = get_settings()
