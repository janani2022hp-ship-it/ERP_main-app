import json
import os
from datetime import datetime, timezone
from pathlib import Path

from sqlalchemy.orm import Session

from app.modules.push.models import PushDeviceToken

try:
    import firebase_admin
    from firebase_admin import credentials, messaging
except Exception:
    firebase_admin = None
    credentials = None
    messaging = None


def register_device_token(
    db: Session,
    *,
    token: str,
    platform: str,
    role: str | None = None,
    user_id: str | None = None,
    device_id: str | None = None,
):
    existing = db.query(PushDeviceToken).filter_by(token=token).first()
    now = datetime.now(timezone.utc)

    if existing is None:
        existing = PushDeviceToken(token=token, created_at=now)
        db.add(existing)

    existing.platform = (platform or "unknown").lower()
    existing.role = role.lower() if role else None
    existing.user_id = user_id
    existing.device_id = device_id
    existing.last_seen_at = now
    db.commit()

    return {"registered": True}


def unregister_device_token(db: Session, token: str):
    deleted = db.query(PushDeviceToken).filter_by(token=token).delete()
    db.commit()
    return {"removed": deleted > 0}


def send_push_message(
    db: Session,
    *,
    title: str,
    body: str,
    token: str | None = None,
    role: str | None = None,
    user_id: str | None = None,
    data: dict[str, str] | None = None,
):
    tokens = _resolve_tokens(db, token=token, role=role, user_id=user_id)
    if not tokens:
        return {"sent": 0, "failed": 0, "message": "No device tokens found"}

    firebase_ready = _ensure_firebase_app()
    if not firebase_ready:
        return {
            "sent": 0,
            "failed": 0,
            "configured": False,
            "message": "Firebase Admin is not configured",
        }

    message = messaging.MulticastMessage(
        tokens=tokens,
        notification=messaging.Notification(title=title, body=body),
        data=data or {},
    )
    response = messaging.send_each_for_multicast(message)

    stale_tokens = [
        tokens[index]
        for index, item in enumerate(response.responses)
        if not item.success and _is_stale_token_error(item.exception)
    ]
    if stale_tokens:
        (
            db.query(PushDeviceToken)
            .filter(PushDeviceToken.token.in_(stale_tokens))
            .delete(synchronize_session=False)
        )
        db.commit()

    return {
        "sent": response.success_count,
        "failed": response.failure_count,
        "configured": True,
    }


def _resolve_tokens(
    db: Session,
    *,
    token: str | None,
    role: str | None,
    user_id: str | None,
):
    if token:
        return [token]

    query = db.query(PushDeviceToken)
    if user_id:
        query = query.filter(PushDeviceToken.user_id == user_id)
    if role:
        query = query.filter(PushDeviceToken.role == role.lower())

    return [item.token for item in query.all()]


def _ensure_firebase_app():
    if firebase_admin is None or credentials is None:
        return False
    if firebase_admin._apps:
        return True

    raw_json = os.getenv("FIREBASE_SERVICE_ACCOUNT_JSON")
    service_account_path = os.getenv("FIREBASE_SERVICE_ACCOUNT_FILE")

    try:
        if raw_json:
            cert = credentials.Certificate(json.loads(raw_json))
        elif service_account_path:
            cert = credentials.Certificate(str(Path(service_account_path)))
        else:
            return False

        firebase_admin.initialize_app(cert)
        return True
    except Exception as exc:
        print(f"Firebase Admin startup skipped: {exc}")
        return False


def _is_stale_token_error(exc: Exception | None):
    if exc is None:
        return False

    text = str(exc).lower()
    return (
        "registration-token-not-registered" in text
        or "invalid-registration-token" in text
    )
