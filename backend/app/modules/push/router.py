from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import decode_access_token
from app.modules.auth.services.auth_service import is_token_revoked
from app.modules.push.schemas import (
    PushMessageRequest,
    PushTokenRegisterRequest,
    PushTokenUnregisterRequest,
)
from app.modules.push.service import (
    register_device_token,
    send_push_message,
    unregister_device_token,
)

router = APIRouter(prefix="/push", tags=["Push Notifications"])
optional_bearer = HTTPBearer(auto_error=False)


@router.post("/register")
def register_push_token(
    payload: PushTokenRegisterRequest,
    credentials: HTTPAuthorizationCredentials | None = Depends(optional_bearer),
    db: Session = Depends(get_db),
):
    user_id = payload.user_id
    role = payload.role

    token_payload = _optional_token_payload(credentials, db)
    if token_payload:
        user_id = user_id or token_payload.get("sub")
        role = role or token_payload.get("role")

    return register_device_token(
        db,
        token=payload.token,
        platform=payload.platform,
        role=role,
        user_id=user_id,
        device_id=payload.device_id,
    )


@router.post("/unregister")
def unregister_push_token(
    payload: PushTokenUnregisterRequest,
    db: Session = Depends(get_db),
):
    return unregister_device_token(db, payload.token)


@router.post("/send")
def send_push(
    payload: PushMessageRequest,
    credentials: HTTPAuthorizationCredentials = Depends(optional_bearer),
    db: Session = Depends(get_db),
):
    _require_sender_role(credentials, db)

    return send_push_message(
        db,
        title=payload.title,
        body=payload.body,
        token=payload.token,
        role=payload.role,
        user_id=payload.user_id,
        data=payload.data,
    )


def _optional_token_payload(
    credentials: HTTPAuthorizationCredentials | None,
    db: Session,
):
    if credentials is None:
        return None
    if is_token_revoked(db, credentials.credentials):
        return None

    try:
        return decode_access_token(credentials.credentials)
    except Exception:
        return None


def _require_sender_role(
    credentials: HTTPAuthorizationCredentials | None,
    db: Session,
):
    token_payload = _optional_token_payload(credentials, db)
    role = (token_payload or {}).get("role")

    if role not in {"admin", "trainer"}:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Only admin or trainer users can send push notifications",
        )
