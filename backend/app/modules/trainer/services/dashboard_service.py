def get_trainer_dashboard_data():
    return {
        "role": "Trainer",
        "title": "Trainer Portal",
        "summary": [
            {"label": "Classes", "value": "0", "icon": "C"},
            {"label": "Students", "value": "0", "icon": "S"},
            {"label": "Tasks", "value": "0", "icon": "T"},
        ],
        "modules": [
            {"title": "Dashboard", "items": ["Class Summary", "Schedule"]},
            {"title": "Students", "items": ["Progress", "Attendance"]},
            {"title": "Assignments", "items": ["Upload", "Review"]},
            {"title": "Live Classes", "items": ["Sessions", "Recordings"]},
        ],
    }
