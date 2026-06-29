from sqlalchemy.orm import Session

from app.modules.admin.models.admin_profile import AdminProfile
from app.modules.parent.models.parent_profile import ParentProfile
from app.modules.student.models.student import Student
from app.shared.models.user import User


def seed_default_profiles(db: Session):
    student = _upsert_user(
        db,
        name="Janani",
        email="student@test.com",
        password="student123",
        role="student",
        total_xp=1280,
        level=4,
        streak=5,
        gems=120,
    )
    student_login = _upsert_user(
        db,
        name="student",
        email="student",
        password="testing",
        role="student",
        total_xp=1280,
        level=4,
        streak=5,
        gems=120,
    )
    _upsert_user(
        db,
        name="trainer",
        email="trainer",
        password="tesing",
        role="trainer",
    )
    _upsert_user(
        db,
        name="ERP Admin",
        email="admin@test.com",
        password="admin123",
        role="admin",
    )
    parent = _upsert_user(
        db,
        name="Parent",
        email="parent@test.com",
        password="parent123",
        role="parent",
    )
    janani_alias = _upsert_user(
        db,
        name="janani",
        email="janani",
        password="Jana@123",
        role="student",
        total_xp=1280,
        level=4,
        streak=5,
        gems=120,
    )

    student_profile = _upsert_student(db, student, "STU-1024")
    _upsert_student(db, student_login, "STUDENT")
    _upsert_student(db, janani_alias, "JANANI")
    _upsert_admin(db)
    _upsert_parent(db, parent, student_profile)
    db.commit()


def _upsert_user(
    db: Session,
    *,
    name: str,
    email: str,
    password: str,
    role: str,
    total_xp: int = 0,
    level: int = 1,
    streak: int = 0,
    gems: int = 0,
):
    user = db.query(User).filter(User.email == email).first()
    if user is None:
        user = User(email=email)
        db.add(user)

    user.name = name
    user.password_hash = password
    user.role = role
    user.total_xp = total_xp
    user.level = level
    user.streak = streak
    user.hearts = 5
    user.gems = gems
    db.flush()
    return user


def _upsert_student(db: Session, user: User, student_code: str):
    student = db.query(Student).filter(Student.student_code == student_code).first()
    if student is None:
        student = Student(student_code=student_code)
        db.add(student)

    student.user_id = user.id
    db.flush()
    return student


def _upsert_parent(db: Session, user: User, student: Student):
    parent = db.query(ParentProfile).filter(ParentProfile.parent_code == "PAR-1024").first()
    if parent is None:
        parent = ParentProfile(parent_code="PAR-1024")
        db.add(parent)

    parent.user_id = user.id
    parent.phone = "+91-90000-00000"
    parent.relation = "Parent"
    parent.student_id = student.id
    db.flush()
    return parent


def _upsert_admin(db: Session):
    admin_user = db.query(User).filter(User.email == "admin@test.com").first()
    admin = db.query(AdminProfile).filter(AdminProfile.employee_code == "ADM-0001").first()
    if admin is None:
        admin = AdminProfile(employee_code="ADM-0001")
        db.add(admin)

    admin.user_id = admin_user.id
    admin.designation = "System Administrator"
    admin.access_level = "full"
    db.flush()
    return admin
