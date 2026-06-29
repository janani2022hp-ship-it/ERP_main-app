from sqlalchemy.exc import SQLAlchemyError
from sqlalchemy.orm import Session

from app.modules.student.models.course import Course


def _fallback_courses():
    return {
        "courses": [
            {
                "id": "python-fundamentals",
                "title": "Python Fundamentals",
                "description": "Start with variables, control flow, and functions.",
                "duration": "12 hrs",
                "progress": 62,
                "watched_hours": "7.5",
                "video_title": "Functions and modules",
                "video_url": "https://samplelib.com/lib/preview/mp4/sample-5s.mp4",
            },
            {
                "id": "robotics-basics",
                "title": "Robotics Basics",
                "description": "Sensors, motors, ESP32 control, and simulation.",
                "duration": "10 hrs",
                "progress": 35,
                "watched_hours": "3.5",
                "video_title": "Motor speed control",
                "video_url": "https://samplelib.com/lib/preview/mp4/sample-5s.mp4",
            },
        ]
    }


def get_student_courses(db: Session):
    try:
        courses = db.query(Course).order_by(Course.created_at.desc()).all()
    except SQLAlchemyError:
        return _fallback_courses()

    if not courses:
        return _fallback_courses()

    return {
        "courses": [
            {
                "id": str(course.id),
                "title": course.title or "Untitled Course",
                "description": course.description or "No description added yet",
                "duration": course.duration or "0 hrs",
                "progress": 0,
                "watched_hours": "0",
                "video_title": f"{course.title or 'Course'} sample lesson",
                "video_url": "https://samplelib.com/lib/preview/mp4/sample-5s.mp4",
            }
            for course in courses
        ]
    }
