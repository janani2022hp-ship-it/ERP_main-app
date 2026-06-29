ROBOTICS_DATA = {
    "lab_stats": [
        {"value": "18", "label": "Kits", "icon": "inventory", "color": "blue"},
        {"value": "42", "label": "Assets", "icon": "qr", "color": "green"},
        {"value": "3", "label": "Damage", "icon": "warning", "color": "red"},
        {"value": "26", "label": "Spares", "icon": "settings", "color": "orange"},
    ],
    "asset_tracking": [
        {"title": "Robotics kit inventory", "detail": "18 kits available"},
        {"title": "QR tracking", "detail": "Scan kit QR to open asset history"},
        {"title": "IoT asset monitoring", "detail": "Temperature and battery online"},
    ],
    "reports_booking": [
        {"title": "Equipment booking", "detail": "Book slots for lab sessions"},
        {"title": "Damage reports", "detail": "Submit issue with photo and notes"},
        {"title": "Spare parts management", "detail": "Motors, wheels, sensors, wires"},
    ],
    "course_builder": [
        {"title": "Video lessons", "detail": "Line follower robot: 12 min"},
        {"title": "PDFs", "detail": "Circuit basics and pin mapping guide"},
        {"title": "Quizzes", "detail": "Sensor calibration quiz ready"},
        {"title": "Assignments", "detail": "Upload robot path test evidence"},
        {"title": "Coding exercises", "detail": "Arduino loop and PWM practice"},
        {"title": "Robotics simulation", "detail": "Virtual lab task attached"},
        {"title": "Live classes", "detail": "Today 6:00 PM"},
        {"title": "Recorded classes", "detail": "8 replays available"},
    ],
    "progress": [
        {"label": "Video lessons", "value": 0.72},
        {"label": "Quizzes", "value": 0.48},
        {"label": "Assignments", "value": 0.66},
        {"label": "Coding exercises", "value": 0.38},
    ],
    "ai_features": [
        {"title": "AI tutor assistant", "detail": "Ask robotics doubts anytime"},
        {"title": "Personalized learning path", "detail": "Next: ultrasonic sensor"},
        {"title": "AI doubt clarification", "detail": "Explain circuit errors"},
        {"title": "AI-generated quizzes", "detail": "5 questions after each lesson"},
        {"title": "AI coding evaluator", "detail": "Checks Arduino and Python code"},
        {"title": "AI speech evaluation", "detail": "Practice project explanation"},
        {"title": "Adaptive difficulty", "detail": "Auto adjusts challenge level"},
    ],
    "simulation": {
        "motor_speed": 58,
        "distance": 34,
        "battery": 76,
        "sensor_simulation": True,
        "iot_monitoring": True,
        "esp32_connected": False,
    },
    "robotics_features": [
        {"title": "Hardware mapping", "detail": "Arduino UNO, ESP32, motor driver"},
        {"title": "Sensor simulation", "detail": "IR, ultrasonic, light, temperature"},
        {"title": "Arduino/ESP32 integration", "detail": "USB or Wi-Fi connection"},
        {"title": "Virtual robotics lab", "detail": "Run robot behavior safely"},
        {"title": "Circuit simulation", "detail": "Validate wiring before hardware"},
    ],
}


def get_robotics_data():
    return ROBOTICS_DATA


def update_robotics_simulation(payload: dict):
    simulation = ROBOTICS_DATA["simulation"]

    for key in (
        "motor_speed",
        "distance",
        "battery",
        "sensor_simulation",
        "iot_monitoring",
        "esp32_connected",
    ):
        if key in payload:
            simulation[key] = payload[key]

    return {
        "success": True,
        "simulation": simulation,
    }
