from datetime import datetime, timezone

from sqlalchemy import Column, DateTime, String, Text

from app.core.database import Base


class PushDeviceToken(Base):
    __tablename__ = "push_device_tokens"

    token = Column(Text, primary_key=True)
    user_id = Column(String(80), nullable=True, index=True)
    role = Column(String(30), nullable=True, index=True)
    platform = Column(String(30), nullable=False, default="unknown")
    device_id = Column(String(120), nullable=True)
    last_seen_at = Column(
        DateTime(timezone=True),
        default=lambda: datetime.now(timezone.utc),
        nullable=False,
    )
    created_at = Column(
        DateTime(timezone=True),
        default=lambda: datetime.now(timezone.utc),
        nullable=False,
    )
