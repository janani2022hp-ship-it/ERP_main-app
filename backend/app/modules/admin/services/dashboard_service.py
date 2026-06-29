from sqlalchemy.orm import Session

from app.shared.models.user import User


def get_admin_dashboard_data(db: Session):
    students = db.query(User).filter(User.role == "student").count()
    parents = db.query(User).filter(User.role == "parent").count()
    admins = db.query(User).filter(User.role == "admin").count()

    return {
        "role": "Admin",
        "title": "Admin Command Center",
        "summary": [
            {"label": "Branches", "value": "0", "icon": "building"},
            {"label": "Students", "value": str(students), "icon": "school"},
            {"label": "Parents", "value": str(parents), "icon": "family"},
            {"label": "Admins", "value": str(admins), "icon": "shield"},
            {"label": "Revenue", "value": "0", "icon": "payment"},
        ],
        "modules": [
            {"title": "Dashboard", "items": ["Global Analytics", "AI Insights"]},
            {"title": "User Management", "items": ["Users", "Roles", "Permissions"]},
            {"title": "Branch Management", "items": ["Branches", "Franchise Branches"]},
            {"title": "CRM", "items": ["Leads", "Admissions", "Counsellors"]},
            {"title": "Student Management", "items": ["Students", "Attendance", "Certificates"]},
            {"title": "LMS", "items": ["Courses", "Lessons", "Assignments"]},
            {"title": "Finance", "items": ["Fees", "GST Billing", "Expenses"]},
            {"title": "HR", "items": ["Employees", "Payroll"]},
            {"title": "AI Platform", "items": ["AI Chatbot", "AI Analytics"]},
            {"title": "Reports", "items": ["Student Reports", "Revenue Reports"]},
            {"title": "Security", "items": ["MFA", "API Security"]},
            {"title": "Settings", "items": ["Platform Settings"]},
        ],
    }
