from sqlalchemy import func, or_
from sqlalchemy.orm import Session

from app.modules.admin.models.admin_profile import AdminProfile
from app.modules.auth.models.revoked_token import RevokedToken
from app.modules.parent.models.parent_profile import ParentProfile
from app.modules.student.models.student import Student
from app.shared.models.user import User


def _verify_password(password: str, password_hash: str) -> bool:
    if password_hash == password:
        return True

    try:
        import bcrypt

        return bcrypt.checkpw(
            password.encode("utf-8"),
            password_hash.encode("utf-8"),
        )
    except Exception:
        return False


def authenticate_user(db: Session, email: str, password: str, role: str):
    login_id = email.strip().lower()
    role_name = role.lower()

    users = (
        db.query(User)
        .filter(
            User.role == role_name,
            or_(
                func.lower(User.email) == login_id,
                func.lower(User.name) == login_id,
            ),
        )
        .all()
    )

    if not users and role_name == "student":
        users = (
            db.query(User)
            .join(Student, Student.user_id == User.id)
            .filter(
                User.role == role_name,
                func.lower(Student.student_code) == login_id,
            )
            .all()
        )

    if not users and role_name == "parent":
        users = (
            db.query(User)
            .join(ParentProfile, ParentProfile.user_id == User.id)
            .filter(
                User.role == role_name,
                func.lower(ParentProfile.parent_code) == login_id,
            )
            .all()
        )

    if not users and role_name == "admin":
        users = (
            db.query(User)
            .join(AdminProfile, AdminProfile.user_id == User.id)
            .filter(
                User.role == role_name,
                func.lower(AdminProfile.employee_code) == login_id,
            )
            .all()
        )

    for user in users:
        if _verify_password(password, user.password_hash):
            return user

    return None


def is_token_revoked(db: Session, token: str) -> bool:
    return (
        db.query(RevokedToken)
        .filter(RevokedToken.token == token)
        .first()
        is not None
    )


def revoke_token(db: Session, token: str, expires_at):
    if is_token_revoked(db, token):
        return {"message": "Already logged out"}

    revoked_token = RevokedToken(token=token, expires_at=expires_at)
    db.add(revoked_token)
    db.commit()

    return {"message": "Logged out successfully"}
