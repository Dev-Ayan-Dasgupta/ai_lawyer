from typing import Annotated

from fastapi import APIRouter, Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.db import get_db
from app.models import AuditEvent, Client, Firm, FirmRole, Matter, User
from app.schemas import (
    AuthResponse,
    ClientCreate,
    ClientRead,
    LoginRequest,
    MatterCreate,
    MatterDetailRead,
    MatterRead,
    RegisterRequest,
    UserInviteRequest,
    UserRead,
)
from app.security import create_access_token, decode_access_token, hash_password, verify_password

router = APIRouter(prefix="/api/v1")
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


@router.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}
