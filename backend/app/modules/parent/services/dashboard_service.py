from app.modules.profiles.profile_service import get_parent_profile
from app.modules.student.services.placement_service import (
    get_parent_mock_test_reports,
    get_parent_notifications,
    get_placement_data,
)


def _parent_student(db):
    profile = get_parent_profile(db)
    if not profile:
        return {
            "name": "Student",
            "student_id": "STU-1024",
            "parent_name": "Parent",
        }

    return {
        "name": profile.get("student_name") or profile.get("student_code") or "Student",
        "student_id": profile.get("student_code") or profile.get("student_id"),
        "parent_name": profile.get("name") or "Parent",
        "parent_email": profile.get("email"),
    }


def get_parent_dashboard_data(db):
    linked_student = _parent_student(db)
    return {
        "role": "Parent",
        "title": f"{linked_student['parent_name']} Portal",
        "summary": [
            {"label": "Attendance", "value": "0", "icon": "📅"},
            {"label": "Fees Due", "value": "₹0", "icon": "💳"},
            {"label": "Homework", "value": "0", "icon": "📘"},
        ],
        "modules": [
            {"title": "Dashboard", "items": ["Child Summary"]},
            {"title": "Attendance", "items": ["Attendance Reports"]},
            {"title": "Fees", "items": ["Payments", "Invoices"]},
            {"title": "Progress Reports", "items": ["Academic Reports"]},
            {"title": "Placement Monitor", "items": ["Applications", "Interview Prep"]},
            {"title": "Homework", "items": ["Assignment Tracking"]},
            {"title": "Notifications", "items": ["Alerts"]},
            {"title": "Communication", "items": ["Trainer Chat"]},
        ],
    }


def get_parent_placement_monitor_data(db=None):
    placement = get_placement_data(db)
    ongoing = placement.get("ongoing_companies", [])
    upcoming = placement.get("upcoming_companies", [])
    all_companies = [*ongoing, *upcoming]
    applied_companies = [company for company in all_companies if company.get("applied")]

    notifications = []
    if db is not None:
        notifications = [
            item.get("message")
            for item in get_parent_notifications(db).get("notifications", [])
            if item.get("message")
        ]
    mock_reports = get_parent_mock_test_reports(db) if db is not None else []

    return {
        "student": {
            "name": "Arjun Kumar",
            "student_id": "STU-1024",
            "course": "AI & Robotics - Batch A",
            "placement_status": "Preparing",
            "resume_readiness": 72,
            "interview_readiness": 64,
            "technical_score": 78,
            "attendance": "92%",
            "course_progress": "78%",
        },
        "summary": {
            "eligible_drives": len(ongoing),
            "upcoming_drives": len(upcoming),
            "applications": len(applied_companies),
            "average_rounds": placement.get("stats", {}).get("rounds_avg", 4),
        },
        "internship": placement.get("internship", {}),
        "internship_openings": placement.get("internship_openings", []),
        "applications": [
            {
                "company": company.get("name"),
                "status": "Applied" if company.get("applied") else company.get("status"),
                "date": company.get("date"),
                "roles": company.get("roles", []),
                "package": company.get("package"),
                "rounds": company.get("rounds", []),
            }
            for company in all_companies
        ],
        "performance": [
            {
                "label": "Resume readiness",
                "value": 72,
                "detail": "Project details need stronger outcomes.",
            },
            {
                "label": "Interview readiness",
                "value": 64,
                "detail": "Practice self introduction and project explanation.",
            },
            {
                "label": "Technical score",
                "value": 78,
                "detail": "Good in Flutter basics, REST APIs, and Python logic.",
            },
            {
                "label": "Placement attendance",
                "value": 92,
                "detail": "Consistent participation in placement sessions.",
            },
        ],
        "mock_test_reports": mock_reports,
        "alerts": notifications
        or [
            "No application submitted yet for ongoing drives.",
            "Resume readiness should reach 80% before the next drive.",
        ],
    }


def get_parent_student_monitor_data(db):
    linked_student = _parent_student(db)
    return {
        "student": {
            "name": linked_student.get("name") or "Student",
            "student_id": linked_student.get("student_id") or "STU-1024",
            "batch": "AI & Robotics - Batch A",
            "course": "AI & Machine Learning",
            "login_status": "Logged in today",
            "attendance": "92%",
            "progress": "78%",
            "homework": "3/4",
            "fees_due": "₹0",
            "certificates": "2",
            "test_average": "84%",
        },
        "monitoring": [
            {
                "title": "Attendance View",
                "detail": "Present today. Monthly attendance is 92%.",
                "status": "Good",
            },
            {
                "title": "Batch",
                "detail": "AI & Robotics - Batch A, weekday evening slot.",
                "status": "Active",
            },
            {
                "title": "Certificates",
                "detail": "2 certificates earned, 1 eligible after course completion.",
                "status": "On track",
            },
            {
                "title": "Test Reports",
                "detail": "Latest test score 84%, practical score 88%.",
                "status": "Improving",
            },
        ],
        "actions": [
            "Fee payment",
            "Progress reports",
            "Homework tracking",
            "Parent-teacher communication",
            "Notifications",
        ],
        "ai": {
            "weekly_summary": "Arjun is consistent this week with strong practical work and improving test performance.",
            "skill_prediction": "Likely strengths: Python basics, robotics logic, and visual problem solving.",
            "learning_recommendations": [
                "Revise sensor simulation for 20 minutes twice this week.",
                "Complete the pending homework before Friday.",
                "Practice one test report correction with the trainer.",
            ],
        },
    }


def get_parent_attendance_details(student_id: str):
    return {
        "studentId": student_id,
        "studentName": "Arjun Kumar",
        "currentLoginStatus": "Online",
        "lastLoginTime": "09:15 AM",
        "lastLogoutTime": "05:10 PM",
        "attendanceRate": "92%",
        "records": [
            {
                "date": "2026-06-11",
                "loginTime": "09:15 AM",
                "logoutTime": "05:10 PM",
                "classStatus": "Present",
                "remarks": "Completed live class and lab work",
            },
            {
                "date": "2026-06-10",
                "loginTime": "09:25 AM",
                "logoutTime": "05:00 PM",
                "classStatus": "Present",
                "remarks": "Submitted assignment",
            },
            {
                "date": "2026-06-09",
                "loginTime": "N/A",
                "logoutTime": "N/A",
                "classStatus": "Absent",
                "remarks": "Leave marked",
            },
        ],
    }
