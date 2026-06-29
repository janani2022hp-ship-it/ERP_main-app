from fastapi import APIRouter

from app.modules.student.services.robotics_service import (
    get_robotics_data,
    update_robotics_simulation,
)

router = APIRouter(
    prefix="/student",
    tags=["Student Robotics"],
)


@router.get("/robotics")
def student_robotics():
    return get_robotics_data()


@router.post("/robotics/simulation")
def update_simulation(payload: dict):
    return update_robotics_simulation(payload)
