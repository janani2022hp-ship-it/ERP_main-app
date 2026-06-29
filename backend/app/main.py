from pathlib import Path

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from sqlalchemy import text

from app.core.database import Base
from app.core.database import SessionLocal
from app.core.database import engine

from app.shared.models.user import User
from app.modules.auth.models.revoked_token import RevokedToken
from app.modules.admin.models.admin_profile import AdminProfile
from app.modules.parent.models.parent_profile import ParentProfile
from app.modules.push.models import PushDeviceToken

from app.modules.student.models.student import Student
from app.modules.student.models.course import Course
from app.modules.student.models.enrollment import Enrollment
from app.modules.student.models.assignment import Assignment
from app.modules.student.models.assignment_submission import AssignmentSubmission
from app.modules.student.models.attendance import Attendance

from app.modules.student.routers.dashboard_router import router as dashboard_router
from app.modules.student.routers.assignment_router import router as assignment_router
from app.modules.student.routers.course_router import router as course_router
from app.modules.student.routers.placement_router import router as placement_router
from app.modules.student.routers.robotics_router import router as robotics_router
from app.modules.admin.routers.dashboard_router import router as admin_dashboard_router
from app.modules.trainer.routers.dashboard_router import router as trainer_dashboard_router
from app.modules.parent.routers.dashboard_router import router as parent_dashboard_router
from app.modules.auth.routers.auth_router import router as auth_router
from app.modules.push.router import router as push_router
from app.modules.profiles.seed_profiles import seed_default_profiles
from app.modules.student.services.interview_syllabus_service import ensure_interview_syllabus_table
from app.modules.student.services.placement_service import ensure_placement_instruction_table

app = FastAPI()

BACKEND_ROOT = Path(__file__).resolve().parents[2]
UPLOAD_DIR = BACKEND_ROOT / "uploads"
UPLOAD_DIR.mkdir(parents=True, exist_ok=True)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth_router)

app.include_router(push_router)

app.include_router(assignment_router)

app.include_router(dashboard_router)

app.include_router(course_router)

app.include_router(placement_router)

app.include_router(robotics_router)

app.include_router(admin_dashboard_router)

app.include_router(trainer_dashboard_router)

app.include_router(parent_dashboard_router)

app.mount("/uploads", StaticFiles(directory=str(UPLOAD_DIR)), name="uploads")


@app.on_event("startup")
def create_database_tables():
    try:
        with engine.begin() as connection:
            connection.execute(
                text(
                    "ALTER TABLE IF EXISTS users "
                    "ADD COLUMN IF NOT EXISTS role VARCHAR(30) NOT NULL DEFAULT 'student'"
                )
            )
        Base.metadata.create_all(bind=engine)
        db = SessionLocal()
        try:
            ensure_interview_syllabus_table(db)
            ensure_placement_instruction_table(db)
            db.commit()
            seed_default_profiles(db)
        finally:
            db.close()
    except Exception as exc:
        print(f"Database startup skipped: {exc}")


@app.get("/")
def root():
    return {
        "message": "ERP Backend Running"
    }


@app.get("/health")
def health():
    return {
        "status": "ok",
        "message": "ERP Backend Running",
    }
