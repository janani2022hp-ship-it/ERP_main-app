from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.core.database import get_db

from app.modules.student.services.dashboard_service import (
    get_dashboard_data
)
from app.modules.profiles.profile_service import get_student_profile

router = APIRouter(
    prefix="/student",
    tags=["Student Dashboard"]
)


@router.get("/dashboard")
def student_dashboard(
    db: Session = Depends(get_db)
):

    return get_dashboard_data(db)


@router.get("/profile")
def student_profile(db: Session = Depends(get_db)):
    return get_student_profile(db) or {}
