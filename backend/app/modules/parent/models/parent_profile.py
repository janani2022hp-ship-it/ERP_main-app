import uuid

from sqlalchemy import Column, ForeignKey, String, TIMESTAMP
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.sql import func

from app.core.database import Base


class ParentProfile(Base):
    __tablename__ = "parent_profiles"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    user_id = Column(UUID(as_uuid=True), ForeignKey("users.id"), unique=True)
    parent_code = Column(String(50), unique=True)
    phone = Column(String(30))
    relation = Column(String(50), default="Parent")
    student_id = Column(UUID(as_uuid=True), ForeignKey("students.id"))
    created_at = Column(TIMESTAMP, server_default=func.now())
