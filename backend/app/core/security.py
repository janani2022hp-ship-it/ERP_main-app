from datetime import datetime, timedelta, timezone
from uuid import uuid4

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

try:
    from jose import JWTError, jwt
except Exception:
    JWTError = Exception
    jwt = None

SECRET_KEY = "change-this-secret-key"
ALGORITHM = "HS256"

bearer_scheme = HTTPBearer()


def decode_access_token(token: str) -> dict:
    if jwt is None:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="JWT support is unavailable. Use backend\\myvenv or install python-jose.",
        )

    try:
        return jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
    except JWTError as exc:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired token",
        ) from exc


def create_access_token(data: dict, expires_delta: timedelta | None = None) -> str:
    if jwt is None:
        return f"local-dev-token-{data.get('sub', uuid4())}-{uuid4()}"

    to_encode = data.copy()
    expire = datetime.now(timezone.utc) + (expires_delta or timedelta(hours=8))
    to_encode.update({"exp": expire})
    return jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)


def get_bearer_token(
    credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme),
) -> str:
    return credentials.credentials


def get_token_expiry(token: str) -> datetime | None:
    payload = decode_access_token(token)
    exp = payload.get("exp")

    if exp is None:
        return None

    return datetime.fromtimestamp(exp, tz=timezone.utc)
