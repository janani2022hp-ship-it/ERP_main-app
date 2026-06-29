from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.modules.profiles.profile_service import get_parent_profile
from app.modules.student.services.placement_service import get_parent_notifications

from app.modules.parent.services.dashboard_service import (
    get_parent_dashboard_data,
    get_parent_attendance_details,
    get_parent_placement_monitor_data,
    get_parent_student_monitor_data,
)

router = APIRouter(prefix="/parent", tags=["Parent Dashboard"])


@router.get("/dashboard")
def parent_dashboard(db: Session = Depends(get_db)):
    return get_parent_dashboard_data(db)


@router.get("/profile")
def parent_profile(db: Session = Depends(get_db)):
    return get_parent_profile(db) or {}


@router.get("/student-monitor")
def parent_student_monitor(db: Session = Depends(get_db)):
    return get_parent_student_monitor_data(db)


@router.get("/placement-monitor")
def parent_placement_monitor(db: Session = Depends(get_db)):
    return get_parent_placement_monitor_data(db)


@router.get("/notifications")
def parent_notifications(db: Session = Depends(get_db)):
    return get_parent_notifications(db)


@router.get("/students/{student_id}/attendance-details")
def parent_attendance_details(student_id: str):
    return get_parent_attendance_details(student_id)
