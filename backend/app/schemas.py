from datetime import datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, EmailStr, Field

from app.models import FirmRole


class RegisterRequest(BaseModel):
    firm_name: str = Field(min_length=2, max_length=200)
    full_name: str = Field(min_length=2, max_length=160)
    email: EmailStr
    password: str = Field(min_length=12, max_length=128)


class LoginRequest(BaseModel):
    email: EmailStr
    password: str


class PasswordResetRequest(BaseModel):
    email: EmailStr


class PasswordResetConfirm(BaseModel):
    token: str = Field(min_length=32, max_length=128)
    new_password: str = Field(min_length=12, max_length=128)


class PasswordResetMessage(BaseModel):
    message: str


class FirmRead(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: str
    name: str


class UserRead(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: str
    firm_id: str
    full_name: str
    email: EmailStr
    role: FirmRole


class AuthResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: UserRead
    firm: FirmRead


class UserInviteRequest(BaseModel):
    full_name: str = Field(min_length=2, max_length=160)
    email: EmailStr
    password: str = Field(min_length=12, max_length=128)
    role: FirmRole


class ClientCreate(BaseModel):
    name: str = Field(min_length=2, max_length=200)
    email: EmailStr | None = None
    phone: str | None = Field(default=None, max_length=40)
    notes: str | None = None


class ClientRead(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: str
    firm_id: str
    name: str
    email: EmailStr | None
    phone: str | None
    notes: str | None
    created_at: datetime


class MatterCreate(BaseModel):
    client_id: str
    title: str = Field(min_length=3, max_length=240)
    court: str | None = Field(default=None, max_length=240)
    case_number: str | None = Field(default=None, max_length=100)
    matter_type: str | None = Field(default=None, max_length=80)


class MatterRead(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: str
    firm_id: str
    client_id: str
    title: str
    court: str | None
    case_number: str | None
    matter_type: str | None
    status: str
    created_at: datetime


class MatterDetailRead(MatterRead):
    client: ClientRead


class MatterStoryCreate(BaseModel):
    kind: Literal["note", "hearing"]
    title: str = Field(min_length=1, max_length=240)
    body: str | None = None
    hearing_type: str | None = Field(default=None, max_length=80)
    court: str | None = Field(default=None, max_length=240)
    billable: bool = False
    event_at: datetime | None = None


class MatterStoryRead(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: str
    matter_id: str
    created_by: str | None
    kind: str
    title: str
    body: str | None
    hearing_type: str | None
    court: str | None
    billable: bool
    event_at: datetime | None
    created_at: datetime


class MatterContactUpsert(BaseModel):
    name: str = Field(min_length=1, max_length=200)
    counsel: str | None = Field(default=None, max_length=200)
    phone: str | None = Field(default=None, max_length=40)
    email: str | None = Field(default=None, max_length=320)
    address: str | None = None
    notes: str | None = None
    court: str | None = Field(default=None, max_length=240)
    court_room: str | None = Field(default=None, max_length=120)


class MatterContactRead(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: str
    matter_id: str
    kind: str
    name: str
    counsel: str | None
    phone: str | None
    email: str | None
    address: str | None
    notes: str | None
    court: str | None
    court_room: str | None
    updated_at: datetime
