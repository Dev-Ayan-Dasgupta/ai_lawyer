import hashlib
import logging
import secrets
import smtplib
from datetime import UTC, datetime, timedelta
from email.message import EmailMessage
from typing import Annotated, Literal
from urllib.parse import urlencode

from fastapi import APIRouter, Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.core.config import settings
from app.db import get_db
from app.models import (
    AuditEvent,
    Client,
    Firm,
    FirmRole,
    Matter,
    MatterContact,
    MatterStoryEntry,
    PasswordResetToken,
    User,
)
from app.schemas import (
    AuthResponse,
    ClientCreate,
    ClientRead,
    LoginRequest,
    MatterCreate,
    MatterContactRead,
    MatterContactUpsert,
    MatterDetailRead,
    MatterRead,
    MatterStoryCreate,
    MatterStoryRead,
    PasswordResetConfirm,
    PasswordResetMessage,
    PasswordResetRequest,
    RegisterRequest,
    UserInviteRequest,
    UserRead,
)
from app.security import create_access_token, decode_access_token, hash_password, verify_password

router = APIRouter(prefix="/api/v1")
logger = logging.getLogger(__name__)
bearer = HTTPBearer(auto_error=False)
Db = Annotated[Session, Depends(get_db)]


def current_user(
    db: Db, credentials: Annotated[HTTPAuthorizationCredentials | None, Depends(bearer)]
) -> User:
    if not credentials:
        raise HTTPException(
            status_code=401,
            detail="Authentication required",
            headers={"WWW-Authenticate": "Bearer"},
        )
    try:
        claims = decode_access_token(credentials.credentials)
    except ValueError as exc:
        raise HTTPException(status_code=401, detail=str(exc)) from exc
    user = db.get(User, claims.get("sub"))
    if not user or not user.is_active or user.firm_id != claims.get("firm_id"):
        raise HTTPException(status_code=401, detail="Account is unavailable")
    return user


CurrentUser = Annotated[User, Depends(current_user)]


def audit(
    db: Session, user: User, action: str, resource: str, resource_id: str | None = None
) -> None:
    db.add(
        AuditEvent(
            firm_id=user.firm_id,
            actor_id=user.id,
            action=action,
            resource_type=resource,
            resource_id=resource_id,
        )
    )


def auth_response(user: User, firm: Firm) -> AuthResponse:
    return AuthResponse(
        access_token=create_access_token(user.id, user.firm_id, user.role.value),
        user=user,
        firm=firm,
    )


@router.post("/auth/register", response_model=AuthResponse, status_code=201)
def register(payload: RegisterRequest, db: Db) -> AuthResponse:
    email = payload.email.lower()
    if db.scalar(select(User.id).where(User.email == email)):
        raise HTTPException(status_code=409, detail="An account with this email already exists")
    firm = Firm(name=payload.firm_name.strip())
    db.add(firm)
    db.flush()
    user = User(
        firm_id=firm.id,
        full_name=payload.full_name.strip(),
        email=email,
        password_hash=hash_password(payload.password),
        role=FirmRole.OWNER,
    )
    db.add(user)
    db.flush()
    audit(db, user, "firm.created", "firm", firm.id)
    db.commit()
    db.refresh(user)
    db.refresh(firm)
    return auth_response(user, firm)


@router.post("/auth/login", response_model=AuthResponse)
def login(payload: LoginRequest, db: Db) -> AuthResponse:
    user = db.scalar(select(User).where(User.email == payload.email.lower()))
    if not user or not user.is_active or not verify_password(payload.password, user.password_hash):
        raise HTTPException(status_code=401, detail="Email or password is incorrect")
    firm = db.get(Firm, user.firm_id)
    return auth_response(user, firm)


@router.post("/auth/forgot-password", response_model=PasswordResetMessage)
def forgot_password(payload: PasswordResetRequest, db: Db) -> PasswordResetMessage:
    user = db.scalar(
        select(User).where(User.email == payload.email.lower(), User.is_active.is_(True))
    )
    if user:
        db.query(PasswordResetToken).filter(PasswordResetToken.user_id == user.id).delete()
        raw_token = secrets.token_urlsafe(32)
        token_hash = hashlib.sha256(raw_token.encode()).hexdigest()
        db.add(
            PasswordResetToken(
                user_id=user.id,
                token_hash=token_hash,
                expires_at=datetime.now(UTC) + timedelta(minutes=30),
            )
        )
        db.commit()
        reset_url = (
            f"{settings.frontend_url.rstrip('/')}/#/reset-password?"
            f"{urlencode({'token': raw_token})}"
        )
        _deliver_password_reset(user.email, reset_url)
    return PasswordResetMessage(
        message="If an active account exists for that email, password reset instructions are on the way."
    )


def _deliver_password_reset(email: str, reset_url: str) -> None:
    if not settings.smtp_host or not settings.smtp_from_email:
        if settings.environment.lower() == "development":
            logger.warning("Development password reset link for %s: %s", email, reset_url)
        else:
            logger.error("Password reset email delivery is not configured")
        return
    message = EmailMessage()
    message["Subject"] = "Reset your CounselOS password"
    message["From"] = settings.smtp_from_email
    message["To"] = email
    message.set_content(
        "We received a request to reset your CounselOS password. "
        f"Use this link within 30 minutes: {reset_url}\n\n"
        "If you did not request this, you can ignore this email."
    )
    try:
        with smtplib.SMTP(settings.smtp_host, settings.smtp_port, timeout=10) as smtp:
            if settings.smtp_use_starttls:
                smtp.starttls()
            if settings.smtp_username and settings.smtp_password:
                smtp.login(settings.smtp_username, settings.smtp_password)
            smtp.send_message(message)
    except (OSError, smtplib.SMTPException):
        logger.exception("Failed to deliver password reset email")


@router.post("/auth/reset-password", response_model=PasswordResetMessage)
def reset_password(payload: PasswordResetConfirm, db: Db) -> PasswordResetMessage:
    token_hash = hashlib.sha256(payload.token.encode()).hexdigest()
    reset_token = db.scalar(
        select(PasswordResetToken).where(PasswordResetToken.token_hash == token_hash)
    )
    now = datetime.now(UTC)
    if not reset_token or reset_token.used_at is not None or reset_token.expires_at <= now:
        raise HTTPException(status_code=400, detail="This reset link is invalid or expired.")
    user = db.get(User, reset_token.user_id)
    if not user or not user.is_active:
        raise HTTPException(status_code=400, detail="This reset link is invalid or expired.")
    user.password_hash = hash_password(payload.new_password)
    reset_token.used_at = now
    db.commit()
    return PasswordResetMessage(message="Your password has been reset. You can now sign in.")


@router.get("/auth/me", response_model=AuthResponse)
def me(user: CurrentUser, db: Db) -> AuthResponse:
    return auth_response(user, db.get(Firm, user.firm_id))


@router.get("/users", response_model=list[UserRead])
def list_users(user: CurrentUser, db: Db) -> list[User]:
    return list(
        db.scalars(
            select(User)
            .where(User.firm_id == user.firm_id, User.is_active.is_(True))
            .order_by(User.full_name)
        )
    )


@router.post("/users", response_model=UserRead, status_code=201)
def invite_user(payload: UserInviteRequest, user: CurrentUser, db: Db) -> User:
    if user.role != FirmRole.OWNER and user.role != FirmRole.PARTNER:
        raise HTTPException(status_code=403, detail="Only firm owners and partners can add users")
    email = payload.email.lower()
    if db.scalar(select(User.id).where(User.firm_id == user.firm_id, User.email == email)):
        raise HTTPException(status_code=409, detail="This email is already part of your firm")
    member = User(
        firm_id=user.firm_id,
        full_name=payload.full_name.strip(),
        email=email,
        password_hash=hash_password(payload.password),
        role=payload.role,
    )
    db.add(member)
    db.flush()
    audit(db, user, "user.created", "user", member.id)
    db.commit()
    db.refresh(member)
    return member


@router.get("/clients", response_model=list[ClientRead])
def list_clients(user: CurrentUser, db: Db) -> list[Client]:
    return list(
        db.scalars(select(Client).where(Client.firm_id == user.firm_id).order_by(Client.name))
    )


@router.post("/clients", response_model=ClientRead, status_code=201)
def create_client(payload: ClientCreate, user: CurrentUser, db: Db) -> Client:
    client = Client(
        firm_id=user.firm_id,
        name=payload.name.strip(),
        email=payload.email.lower() if payload.email else None,
        phone=payload.phone,
        notes=payload.notes,
    )
    db.add(client)
    db.flush()
    audit(db, user, "client.created", "client", client.id)
    db.commit()
    db.refresh(client)
    return client


@router.get("/matters", response_model=list[MatterRead])
def list_matters(user: CurrentUser, db: Db) -> list[Matter]:
    return list(
        db.scalars(
            select(Matter).where(Matter.firm_id == user.firm_id).order_by(Matter.created_at.desc())
        )
    )


@router.get("/matters/{matter_id}", response_model=MatterDetailRead)
def get_matter(matter_id: str, user: CurrentUser, db: Db) -> MatterDetailRead:
    matter = db.scalar(select(Matter).where(Matter.id == matter_id, Matter.firm_id == user.firm_id))
    if not matter:
        raise HTTPException(status_code=404, detail="Matter not found in this firm")
    client = db.scalar(
        select(Client).where(Client.id == matter.client_id, Client.firm_id == user.firm_id)
    )
    if not client:
        raise HTTPException(status_code=404, detail="Matter client not found in this firm")
    return MatterDetailRead(
        **MatterRead.model_validate(matter).model_dump(),
        client=ClientRead.model_validate(client),
    )


@router.post("/matters", response_model=MatterRead, status_code=201)
def create_matter(payload: MatterCreate, user: CurrentUser, db: Db) -> Matter:
    client = db.scalar(
        select(Client).where(Client.id == payload.client_id, Client.firm_id == user.firm_id)
    )
    if not client:
        raise HTTPException(status_code=404, detail="Client not found in this firm")
    matter = Matter(
        firm_id=user.firm_id,
        client_id=client.id,
        title=payload.title.strip(),
        court=payload.court,
        case_number=payload.case_number,
        matter_type=payload.matter_type,
    )
    db.add(matter)
    db.flush()
    audit(db, user, "matter.created", "matter", matter.id)
    db.commit()
    db.refresh(matter)
    return matter


@router.get("/matters/{matter_id}/story", response_model=list[MatterStoryRead])
def list_matter_story(matter_id: str, user: CurrentUser, db: Db) -> list[MatterStoryEntry]:
    matter = db.scalar(select(Matter.id).where(Matter.id == matter_id, Matter.firm_id == user.firm_id))
    if not matter:
        raise HTTPException(status_code=404, detail="Matter not found in this firm")
    return list(
        db.scalars(
            select(MatterStoryEntry)
            .where(MatterStoryEntry.matter_id == matter_id, MatterStoryEntry.firm_id == user.firm_id)
            .order_by(func.coalesce(MatterStoryEntry.event_at, MatterStoryEntry.created_at).desc())
        )
    )


@router.post(
    "/matters/{matter_id}/story", response_model=MatterStoryRead, status_code=201
)
def create_matter_story(
    matter_id: str, payload: MatterStoryCreate, user: CurrentUser, db: Db
) -> MatterStoryEntry:
    matter = db.scalar(select(Matter.id).where(Matter.id == matter_id, Matter.firm_id == user.firm_id))
    if not matter:
        raise HTTPException(status_code=404, detail="Matter not found in this firm")
    if payload.kind == "note" and not (payload.body or "").strip():
        raise HTTPException(status_code=422, detail="A note must include some text")
    if payload.kind == "hearing" and payload.event_at is None:
        raise HTTPException(status_code=422, detail="A hearing must include a date")
    entry = MatterStoryEntry(
        firm_id=user.firm_id,
        matter_id=matter_id,
        created_by=user.id,
        kind=payload.kind,
        title=payload.title.strip(),
        body=payload.body.strip() if payload.body else None,
        hearing_type=payload.hearing_type,
        court=payload.court,
        billable=payload.billable,
        event_at=payload.event_at,
    )
    db.add(entry)
    db.flush()
    audit(db, user, f"matter.story.{payload.kind}.created", "matter_story_entry", entry.id)
    db.commit()
    db.refresh(entry)
    return entry


@router.get("/matters/{matter_id}/contacts", response_model=list[MatterContactRead])
def list_matter_contacts(matter_id: str, user: CurrentUser, db: Db) -> list[MatterContact]:
    matter = db.scalar(select(Matter.id).where(Matter.id == matter_id, Matter.firm_id == user.firm_id))
    if not matter:
        raise HTTPException(status_code=404, detail="Matter not found in this firm")
    return list(
        db.scalars(
            select(MatterContact)
            .where(MatterContact.matter_id == matter_id, MatterContact.firm_id == user.firm_id)
            .order_by(MatterContact.kind)
        )
    )


@router.put(
    "/matters/{matter_id}/contacts/{contact_type}", response_model=MatterContactRead
)
def upsert_matter_contact(
    matter_id: str,
    contact_type: Literal["client", "opposing_party", "judge"],
    payload: MatterContactUpsert,
    user: CurrentUser,
    db: Db,
) -> MatterContact:
    matter = db.scalar(select(Matter.id).where(Matter.id == matter_id, Matter.firm_id == user.firm_id))
    if not matter:
        raise HTTPException(status_code=404, detail="Matter not found in this firm")
    contact = db.scalar(
        select(MatterContact).where(
            MatterContact.matter_id == matter_id,
            MatterContact.firm_id == user.firm_id,
            MatterContact.kind == contact_type,
        )
    )
    if contact is None:
        contact = MatterContact(
            firm_id=user.firm_id,
            matter_id=matter_id,
            kind=contact_type,
            name=payload.name.strip(),
        )
        db.add(contact)
    for field in ("counsel", "phone", "email", "address", "notes", "court", "court_room"):
        value = getattr(payload, field)
        setattr(contact, field, value.strip() if value else None)
    contact.name = payload.name.strip()
    contact.updated_at = datetime.now(UTC)
    db.flush()
    audit(db, user, "matter.contact.updated", "matter_contact", contact.id)
    db.commit()
    db.refresh(contact)
    return contact


@router.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}
