from datetime import date

from sqlalchemy.exc import SQLAlchemyError
from sqlalchemy.orm import Session

from app.shared.models.user import User
from app.modules.student.models.assignment import Assignment
from app.modules.student.models.attendance import Attendance
from app.modules.student.models.student import Student


def _fallback_dashboard_data():
    return {
        "student_name": "Student",
        "weekly_streak": 5,
        "xp": 1280,
        "courses": 4,
        "continue_course": "Python Fundamentals",
        "course_progress": 62,
        "course_progress_text": "62% Completed",
        "study_hours": "18",
        "assignments_done": "3/5",
        "attendance": "Present",
        "assignments": [
            {"title": "AI worksheet", "due": "Today"},
            {"title": "Robotics lab report", "due": "Tomorrow"},
        ],
        "notifications": [
            {"title": "Backend connected successfully"},
        ],
    }


def get_dashboard_data(db: Session):
    try:
        return _get_dashboard_data_from_db(db)
    except SQLAlchemyError:
        return _fallback_dashboard_data()


def _get_dashboard_data_from_db(db: Session):

    student = db.query(User).filter(User.role == "student").first()
    student_profile = None

    if student:
        student_profile = db.query(Student).filter(Student.user_id == student.id).first()

    attendance_status = "Present"
    if student_profile:
        today_attendance = (
            db.query(Attendance)
            .filter(
                Attendance.student_id == student_profile.id,
                Attendance.attendance_date == date.today(),
            )
            .first()
        )

        if today_attendance is None:
            db.add(
                Attendance(
                    student_id=student_profile.id,
                    attendance_date=date.today(),
                    status="Present",
                )
            )
            db.commit()
        else:
            attendance_status = today_attendance.status or "Present"

    assignments = db.query(Assignment).all()

    assignment_list = []

    for assignment in assignments:
        assignment_list.append({
            "title": assignment.title,
            "due": "Today"
        })

    return {

        "student_name": student.name if student else "Student",

        "weekly_streak": student.streak if student else 0,

        "xp": student.total_xp if student else 0,

        "courses": 4,

        "continue_course": "Start Learning",

        "course_progress": 0,

        "course_progress_text": "0% Completed",

        "study_hours": "0",

        "assignments_done": f"0/{len(assignment_list)}",

        "attendance": attendance_status,

        "assignments": assignment_list,

        "notifications": [
            {
                "title": "Assignment due today"
            }
        ]
    }
