from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8", extra="ignore")

    app_name: str = "CounselOS API"
    environment: str = "development"
    database_url: str = "postgresql+psycopg://counsel:counsel@localhost:5433/counselos"
    jwt_secret: str = "change-me-before-deployment"
    jwt_expire_minutes: int = 60
    cors_origins: list[str] = [
        "http://localhost:3000",
        "http://localhost:5001",
        "http://localhost:5173",
    ]


settings = Settings()
