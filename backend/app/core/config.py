from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8", extra="ignore")

    app_name: str = "CounselOS API"
    environment: str = "development"
    database_url: str = "postgresql+psycopg://counsel:counsel@localhost:5433/counselos"
    jwt_secret: str = "change-me-before-deployment"
    jwt_expire_minutes: int = 60
    frontend_url: str = "http://localhost:5001"
    smtp_host: str | None = None
    smtp_port: int = 587
    smtp_username: str | None = None
    smtp_password: str | None = None
    smtp_from_email: str | None = None
    smtp_use_starttls: bool = True
    cors_origins: list[str] = [
        "http://localhost:3000",
        "http://localhost:5001",
        "http://localhost:5173",
    ]


settings = Settings()
