from sqlalchemy.orm import Session, aliased

from app.modules.admin.models.admin_profile import AdminProfile
from app.modules.parent.models.parent_profile import ParentProfile
from app.modules.student.models.student import Student
from app.shared.models.user import User


def get_user_by_role(db: Session, role: str):
    return (
        db.query(User)
        .filter(User.role == role.lower())
        .order_by(User.name.asc())
        .first()
    )


def get_student_profile(db: Session):
    row = (
        db.query(User, Student)
        .join(Student, Student.user_id == User.id)
        .filter(User.role == "student")
        .order_by(User.name.asc())
        .first()
    )
    if row is None:
        return None

    user, student = row
    return {
        "id": str(user.id),
        "name": user.name,
        "email": user.email,
        "role": user.role,
        "profile_image": user.profile_image,
        "student_id": str(student.id),
        "student_code": student.student_code,
        "branch_id": str(student.branch_id) if student.branch_id else None,
        "course_id": str(student.course_id) if student.course_id else None,
        "admission_date": student.admission_date.isoformat()
        if student.admission_date
        else None,
        "xp": user.total_xp or 0,
        "level": user.level or 1,
        "streak": user.streak or 0,
        "hearts": user.hearts or 0,
        "gems": user.gems or 0,
    }


def get_parent_profile(db: Session):
    StudentUser = aliased(User)
    row = (
        db.query(User, ParentProfile, Student, StudentUser)
        .join(ParentProfile, ParentProfile.user_id == User.id)
        .outerjoin(Student, Student.id == ParentProfile.student_id)
        .outerjoin(StudentUser, StudentUser.id == Student.user_id)
        .filter(User.role == "parent")
        .order_by(User.name.asc())
        .first()
    )
    if row is None:
        return None

    user, parent, student, student_user = row
    return {
        "id": str(user.id),
        "name": user.name,
        "email": user.email,
        "role": user.role,
        "profile_image": user.profile_image,
        "parent_id": str(parent.id),
        "parent_code": parent.parent_code,
        "phone": parent.phone,
        "relation": parent.relation,
        "student_id": str(student.id) if student else None,
        "student_code": student.student_code if student else None,
        "student_name": student_user.name if student_user else None,
    }


def get_admin_profile(db: Session):
    row = (
        db.query(User, AdminProfile)
        .join(AdminProfile, AdminProfile.user_id == User.id)
        .filter(User.role == "admin")
        .order_by(User.name.asc())
        .first()
    )
    if row is None:
        return None

    user, admin = row
    return {
        "id": str(user.id),
        "name": user.name,
        "email": user.email,
        "role": user.role,
        "profile_image": user.profile_image,
        "admin_id": str(admin.id),
        "employee_code": admin.employee_code,
        "designation": admin.designation,
        "access_level": admin.access_level,
    }
