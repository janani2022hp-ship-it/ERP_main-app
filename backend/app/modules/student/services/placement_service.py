import json
import random

from sqlalchemy import text
from sqlalchemy.exc import SQLAlchemyError
from sqlalchemy.orm import Session


PLACEMENT_DATA = {
    "stats": {
        "ongoing": 2,
        "upcoming": 2,
        "rounds_avg": 4,
    },
    "internship": {
        "project": "AI Resume Screening Dashboard",
        "deadline": "Final submission due: 05 Jul",
        "progress": 68,
        "milestones": [
            "Project kickoff completed",
            "UI and API integration due 21 Jun",
            "Mentor review demo due 28 Jun",
            "Final submission due 05 Jul",
        ],
        "logs": [
            "Weekly log submitted: API integration at 70%",
            "Daily log submitted: resume ranking UI completed",
        ],
        "github": [
            "8 commits pushed this week",
            "Last branch: feature/internship-dashboard",
            "GitHub linked to internship tracker",
        ],
        "mentor_feedback": (
            "Mentor rating 4.6/5. Improve error states and API retry handling."
        ),
        "certificate": "Completion certificate available after final review.",
    },
    "internship_openings": [
        {
            "id": "pinesphere-flutter-internship",
            "company": "Pinesphere Partner Network",
            "role": "Flutter Internship",
            "type": "Internship",
            "location": "Coimbatore / Remote",
            "match": 92,
            "status": "Open",
        },
        {
            "id": "tcs-ion-data-analyst-intern",
            "company": "TCS iON",
            "role": "Data Analyst Intern",
            "type": "Internship",
            "location": "Chennai",
            "match": 84,
            "status": "Under review",
        },
        {
            "id": "infosys-junior-flutter-developer",
            "company": "Infosys Springboard",
            "role": "Junior Flutter Developer",
            "type": "Job",
            "location": "Bengaluru",
            "match": 78,
            "status": "Applied",
        },
    ],
    "ongoing_companies": [
        {
            "id": "infosys-springboard",
            "name": "Infosys Springboard",
            "status": "Ongoing",
            "date": "Applications close: 18 Jun",
            "roles": ["Junior Flutter Developer", "QA Automation Trainee"],
            "package": "3.6 - 5 LPA",
            "job_description": (
                "Build mobile screens, connect REST APIs, fix UI bugs, write "
                "basic widget tests, and document delivery status."
            ),
            "rounds": [
                "Aptitude and logical reasoning",
                "Coding task or debugging round",
                "Technical interview",
                "HR discussion",
            ],
            "color": "blue",
            "applied": False,
        },
        {
            "id": "tcs-ion",
            "name": "TCS iON",
            "status": "Ongoing",
            "date": "Drive date: 22 Jun",
            "roles": ["Python Developer Trainee", "Data Analyst Intern"],
            "package": "3 - 4.5 LPA",
            "job_description": (
                "Work on Python scripts, SQL reports, dashboards, data "
                "cleaning, and client support under a senior engineer."
            ),
            "rounds": [
                "Online aptitude test",
                "Python and SQL assessment",
                "Project explanation round",
                "Managerial and HR interview",
            ],
            "color": "green",
            "applied": False,
        },
    ],
    "upcoming_companies": [
        {
            "id": "zoho-schools-partner-drive",
            "name": "Zoho Schools Partner Drive",
            "status": "Upcoming",
            "date": "Expected: 30 Jun",
            "roles": ["Software Engineer Trainee", "Technical Support Engineer"],
            "package": "4 - 6 LPA",
            "job_description": (
                "Solve programming problems, understand product workflows, "
                "troubleshoot customer cases, and communicate solutions clearly."
            ),
            "rounds": [
                "Programming basics test",
                "Advanced coding or case study",
                "Technical panel",
                "Culture and HR round",
            ],
            "color": "orange",
            "applied": False,
        },
        {
            "id": "pinesphere-partner-network",
            "name": "Pinesphere Partner Network",
            "status": "Upcoming",
            "date": "Expected: 5 Jul",
            "roles": ["AI Tools Intern", "Frontend Developer Intern"],
            "package": "Internship + PPO",
            "job_description": (
                "Create AI-assisted workflows, prepare prompts, design "
                "responsive Flutter UI, and present weekly progress."
            ),
            "rounds": [
                "Resume shortlisting",
                "Portfolio or project demo",
                "Technical interview",
                "Final HR discussion",
            ],
            "color": "purple",
            "applied": False,
        },
    ],
    "resume_steps": [
        {
            "title": "Add a clear headline",
            "detail": "Example: Flutter Developer Trainee | Python | SQL | REST APIs.",
        },
        {
            "title": "Show projects first",
            "detail": "Add 2-3 projects with problem, tech stack, features, and result.",
        },
        {
            "title": "Use measurable points",
            "detail": "Write outcomes like built 8 screens, reduced bugs, or completed 5 APIs.",
        },
        {
            "title": "Keep it one page",
            "detail": "Use simple sections: summary, skills, projects, education, certifications.",
        },
    ],
    "interview_prep": [
        {
            "title": "Before interview",
            "detail": "Revise your projects, resume points, company profile, and role description.",
        },
        {
            "title": "Technical round",
            "detail": "Prepare OOP, DBMS, SQL, Git, REST API, Flutter widgets, and basic coding.",
        },
        {
            "title": "Project round",
            "detail": "Explain what you built, why you built it, challenges, and your exact work.",
        },
        {
            "title": "HR round",
            "detail": "Prepare self introduction, strengths, weakness, location, salary, and goals.",
        },
    ],
    "interview_details": [
        {
            "title": "Round 1: Aptitude",
            "detail": "Practice percentages, time and work, logical series, and verbal basics.",
        },
        {
            "title": "Round 2: Coding",
            "detail": "Solve arrays, strings, loops, functions, SQL queries, and debugging tasks.",
        },
        {
            "title": "Round 3: Technical",
            "detail": "Answer from your resume, projects, APIs, database, and framework knowledge.",
        },
        {
            "title": "Round 4: HR",
            "detail": "Speak clearly about yourself, strengths, goals, availability, and confidence.",
        },
    ],
}


def get_placement_data(db: Session | None = None):
    if db is not None:
        try:
            return _get_placement_data_from_db(db)
        except SQLAlchemyError:
            db.rollback()

    for group in ("ongoing_companies", "upcoming_companies"):
        for company in PLACEMENT_DATA[group]:
            resume_file = company.get("resume_file")
            if resume_file:
                company["resume_url"] = (
                    f"/api/student/placement/{company['id']}/resume/{resume_file}"
                )
    return PLACEMENT_DATA


def generate_interview_questions(payload: dict):
    round_name = _clean_practice_value(payload.get("round"), "Technical")
    topic = _clean_practice_value(payload.get("topic"), "student projects")
    difficulty = _clean_practice_value(payload.get("difficulty"), "Medium")
    count = _practice_count(payload.get("count"), 6, 10)

    templates = _question_templates_for_round(round_name)
    rng = random.SystemRandom()
    rng.shuffle(templates)
    questions = [
        template.format(topic=topic, difficulty=difficulty.lower())
        for template in templates[:count]
    ]
    return {
        "round": round_name,
        "topic": topic,
        "difficulty": difficulty,
        "questions": questions,
    }


def generate_interview_quiz(payload: dict):
    round_name = _clean_practice_value(payload.get("round"), "Technical")
    topic = _clean_practice_value(payload.get("topic"), "student projects")
    difficulty = _clean_practice_value(payload.get("difficulty"), "Medium")
    count = _practice_count(payload.get("count"), 5, 8)

    rng = random.SystemRandom()
    quiz = _quiz_bank_for_round(round_name, topic, difficulty)
    rng.shuffle(quiz)
    quiz = quiz[:count]
    for item in quiz:
        options = list(item["options"])
        rng.shuffle(options)
        item["options"] = options
    return {
        "round": round_name,
        "topic": topic,
        "difficulty": difficulty,
        "quiz": quiz[:count],
    }


def _round_key(round_name: str) -> str:
    lowered = round_name.strip().lower()
    if "apt" in lowered:
        return "aptitude"
    if "cod" in lowered:
        return "coding"
    if "hr" in lowered:
        return "hr"
    return "technical"


def _question_templates_for_round(round_name: str) -> list[str]:
    key = _round_key(round_name)
    banks = {
        "aptitude": [
            "Solve this percentage problem and show the formula: a value increases by 20% and then decreases by 10%. What is the net change?",
            "A train crosses a pole in 18 seconds at 60 km/h. Find the train length.",
            "If 6 workers finish a task in 12 days, how many days will 9 workers take?",
            "Find the next number in the series: 3, 7, 15, 31, 63, ?",
            "A shopkeeper gives 10% discount and still earns 20% profit. Find the marked price if cost price is 500.",
            "Two numbers are in the ratio 3:5 and their sum is 96. Find both numbers.",
            "A pipe fills a tank in 8 hours and another empties it in 12 hours. How long to fill the tank together?",
            "Find simple interest on 8000 at 12% per year for 2 years.",
            "A bag has 5 red and 7 blue balls. What is the probability of picking a red ball?",
            "A person travels 120 km in 3 hours. What speed is needed to cover 200 km in 4 hours?",
        ],
        "coding": [
            "Write an algorithm to reverse a string without using built-in reverse functions.",
            "Write code logic to find the second largest number in an array.",
            "Explain how you would remove duplicates from a list while keeping order.",
            "Write pseudocode to count vowels and consonants in a string.",
            "Solve a coding problem using loops: print the frequency of each character in a word.",
            "Write logic to check whether a number is prime.",
            "Explain how you would debug a failing API response in code.",
            "Write a function to find factorial using recursion and explain the base case.",
            "Given an array of integers, how will you find pairs with a target sum?",
            "Write SQL or code logic to fetch records created in the last 7 days.",
        ],
        "technical": [
            "Explain the core concept of {topic} and where you used it in a project.",
            "What are the common errors in {topic}, and how do you debug them?",
            "Compare two important features or tools related to {topic}.",
            "Explain a real project architecture where {topic} is used.",
            "What performance issue can happen in {topic}, and how would you fix it?",
            "Which best practices should be followed when working with {topic}?",
            "How do you test or validate work done using {topic}?",
            "Explain one advanced {difficulty} concept in {topic}.",
            "What security or reliability concern should be considered in {topic}?",
            "How would you explain {topic} to a junior developer?",
        ],
        "hr": [
            "Tell me about yourself for this role.",
            "Why should we hire you?",
            "What are your strengths and weaknesses?",
            "Describe a time you solved a difficult problem.",
            "How do you handle feedback or criticism?",
            "Why do you want to work with our company?",
            "Where do you see yourself in the next 2 years?",
            "Tell me about a project you are proud of.",
            "How do you manage pressure or deadlines?",
            "Do you prefer working alone or in a team? Why?",
        ],
    }
    return list(banks[key])


def _quiz_bank_for_round(
    round_name: str,
    topic: str,
    difficulty: str,
) -> list[dict]:
    key = _round_key(round_name)
    if key == "aptitude":
        return [
            {
                "question": "A number is increased by 20% and then decreased by 20%. What is the final change?",
                "options": ["4% decrease", "No change", "4% increase", "2% decrease"],
                "answer": "4% decrease",
            },
            {
                "question": "If 8 workers complete work in 15 days, how many days will 12 workers take?",
                "options": ["10 days", "12 days", "18 days", "20 days"],
                "answer": "10 days",
            },
            {
                "question": "Find the next number: 2, 6, 12, 20, 30, ?",
                "options": ["42", "40", "36", "44"],
                "answer": "42",
            },
            {
                "question": "The average of 5 numbers is 18. What is their total?",
                "options": ["90", "85", "95", "100"],
                "answer": "90",
            },
            {
                "question": "A product costs 800 and is sold for 1000. What is the profit percentage?",
                "options": ["25%", "20%", "15%", "30%"],
                "answer": "25%",
            },
            {
                "question": "What is 15% of 240?",
                "options": ["36", "32", "40", "30"],
                "answer": "36",
            },
            {
                "question": "A train speed is 72 km/h. What is the speed in m/s?",
                "options": ["20 m/s", "18 m/s", "22 m/s", "24 m/s"],
                "answer": "20 m/s",
            },
            {
                "question": "If the ratio of A:B is 4:7 and A is 28, what is B?",
                "options": ["49", "42", "56", "35"],
                "answer": "49",
            },
        ]
    if key == "coding":
        return [
            {
                "question": "Which approach is best to find the largest number in an unsorted array?",
                "options": ["Loop once and track max", "Sort every time", "Use nested loops", "Pick first element always"],
                "answer": "Loop once and track max",
            },
            {
                "question": "What is the time complexity of a single loop over n items?",
                "options": ["O(n)", "O(1)", "O(n^2)", "O(log n)"],
                "answer": "O(n)",
            },
            {
                "question": "Which condition is needed in recursion?",
                "options": ["Base case", "Infinite loop", "Random variable", "Print statement only"],
                "answer": "Base case",
            },
            {
                "question": "Which data structure follows FIFO?",
                "options": ["Queue", "Stack", "Tree", "Graph"],
                "answer": "Queue",
            },
            {
                "question": "What is the best way to debug a failing function?",
                "options": ["Check inputs, expected output, and failing line", "Rewrite everything", "Ignore logs", "Remove tests"],
                "answer": "Check inputs, expected output, and failing line",
            },
            {
                "question": "Which SQL command reads data from a table?",
                "options": ["SELECT", "INSERT", "UPDATE", "DELETE"],
                "answer": "SELECT",
            },
            {
                "question": "What does a boolean function usually return?",
                "options": ["true or false", "Only string", "Only list", "Only null"],
                "answer": "true or false",
            },
            {
                "question": "Which loop is commonly used when number of iterations is known?",
                "options": ["for loop", "try block", "class", "import"],
                "answer": "for loop",
            },
        ]
    if key == "hr":
        return [
            {
                "question": "What is the best way to answer 'Tell me about yourself'?",
                "options": ["Give a brief education, skills, project, and role fit summary", "Share unrelated personal stories", "Say only your name", "Ask to skip"],
                "answer": "Give a brief education, skills, project, and role fit summary",
            },
            {
                "question": "How should you answer a weakness question?",
                "options": ["Mention a real weakness and improvement action", "Say you have no weakness", "Blame others", "Avoid the question"],
                "answer": "Mention a real weakness and improvement action",
            },
            {
                "question": "Which answer is best for handling pressure?",
                "options": ["Prioritize tasks, communicate early, and stay calm", "Panic silently", "Stop working", "Argue with the team"],
                "answer": "Prioritize tasks, communicate early, and stay calm",
            },
            {
                "question": "What should you include when explaining a project to HR?",
                "options": ["Problem, your role, result, and learning", "Only code syntax", "Only team names", "Nothing technical at all"],
                "answer": "Problem, your role, result, and learning",
            },
            {
                "question": "What is a professional response to feedback?",
                "options": ["Listen, clarify, and improve", "Reject immediately", "Ignore it", "Complain"],
                "answer": "Listen, clarify, and improve",
            },
            {
                "question": "What should you avoid in HR interviews?",
                "options": ["Negative comments about previous teams", "Clear communication", "Confidence", "Examples"],
                "answer": "Negative comments about previous teams",
            },
            {
                "question": "How should you answer 'Why should we hire you'?",
                "options": ["Connect skills, projects, and learning attitude to the role", "Say you need a job", "Give no reason", "Talk only about salary"],
                "answer": "Connect skills, projects, and learning attitude to the role",
            },
            {
                "question": "Which tone is best in HR round?",
                "options": ["Confident and respectful", "Careless", "Aggressive", "Silent"],
                "answer": "Confident and respectful",
            },
        ]
    return [
        {
            "question": f"What is the best explanation of {topic} in a technical interview?",
            "options": ["Concept, use case, project example, and result", "Only definition", "Unrelated story", "No example"],
            "answer": "Concept, use case, project example, and result",
        },
        {
            "question": f"What should you do when {topic} fails in a project?",
            "options": ["Check logs, inputs, configuration, and reproduce the issue", "Guess randomly", "Delete the feature", "Ignore the error"],
            "answer": "Check logs, inputs, configuration, and reproduce the issue",
        },
        {
            "question": f"Which detail makes a {topic} answer stronger?",
            "options": ["A real project scenario", "Only copied theory", "A very long intro", "No result"],
            "answer": "A real project scenario",
        },
        {
            "question": f"What should be tested when using {topic}?",
            "options": ["Expected behavior, edge cases, and failure cases", "Only UI color", "Only file name", "Nothing"],
            "answer": "Expected behavior, edge cases, and failure cases",
        },
        {
            "question": f"What is a good {difficulty} level answer style for {topic}?",
            "options": ["Explain tradeoffs and practical implementation", "Give one word", "Avoid examples", "Talk about HR only"],
            "answer": "Explain tradeoffs and practical implementation",
        },
        {
            "question": f"How can you prove experience in {topic}?",
            "options": ["Show project, code, demo, or measurable result", "Say trust me", "Avoid details", "Change topic"],
            "answer": "Show project, code, demo, or measurable result",
        },
        {
            "question": f"What is important while learning {topic}?",
            "options": ["Practice, debugging, documentation, and review", "Only watching videos", "Skipping basics", "Memorizing blindly"],
            "answer": "Practice, debugging, documentation, and review",
        },
        {
            "question": f"What should a student avoid when answering about {topic}?",
            "options": ["Unverified claims", "Project examples", "Clear flow", "Short summary"],
            "answer": "Unverified claims",
        },
    ]


def submit_mock_test_result(
    payload: dict,
    db: Session | None = None,
    student_id: str = "STU-1024",
):
    round_name = _clean_practice_value(payload.get("round"), "Technical")
    topic = _clean_practice_value(payload.get("topic"), "student projects")
    difficulty = _clean_practice_value(payload.get("difficulty"), "Medium")
    quiz = payload.get("quiz") if isinstance(payload.get("quiz"), list) else []
    answers = payload.get("answers") if isinstance(payload.get("answers"), dict) else {}

    details = []
    correct = 0
    for index, item in enumerate(quiz):
        if not isinstance(item, dict):
            continue
        answer_key = str(index)
        selected = str(answers.get(answer_key) or answers.get(index) or "")
        correct_answer = str(item.get("answer") or "")
        is_correct = selected == correct_answer and bool(correct_answer)
        if is_correct:
            correct += 1
        details.append(
            {
                "question": str(item.get("question") or "Question"),
                "selected": selected,
                "answer": correct_answer,
                "is_correct": is_correct,
            }
        )

    total = len(details)
    score = round((correct / total) * 100) if total else 0
    feedback = _mock_test_feedback(score, round_name, topic)
    result = {
        "success": True,
        "student_id": student_id,
        "round": round_name,
        "topic": topic,
        "difficulty": difficulty,
        "score": score,
        "correct": correct,
        "total": total,
        "feedback": feedback,
        "details": details,
    }

    if db is not None:
        try:
            ensure_mock_test_result_table(db)
            db.execute(
                text(
                    """
                    INSERT INTO placement_mock_test_results (
                        student_id,
                        round_name,
                        topic,
                        difficulty,
                        score,
                        correct_count,
                        total_count,
                        feedback,
                        questions_json,
                        answers_json
                    )
                    VALUES (
                        :student_id,
                        :round_name,
                        :topic,
                        :difficulty,
                        :score,
                        :correct_count,
                        :total_count,
                        :feedback,
                        :questions_json,
                        :answers_json
                    )
                    """
                ),
                {
                    "student_id": student_id,
                    "round_name": round_name,
                    "topic": topic,
                    "difficulty": difficulty,
                    "score": score,
                    "correct_count": correct,
                    "total_count": total,
                    "feedback": feedback,
                    "questions_json": json.dumps(quiz),
                    "answers_json": json.dumps(details),
                },
            )
            _notify_parent_mock_test_result(
                db,
                student_id=student_id,
                round_name=round_name,
                topic=topic,
                score=score,
            )
            db.commit()
        except SQLAlchemyError:
            db.rollback()
            result["success"] = False

    return result


def get_parent_mock_test_reports(
    db: Session | None = None,
    student_id: str = "STU-1024",
):
    if db is None:
        return []

    try:
        ensure_mock_test_result_table(db)
        rows = db.execute(
            text(
                """
                SELECT
                    id,
                    student_id,
                    round_name,
                    topic,
                    difficulty,
                    score,
                    correct_count,
                    total_count,
                    feedback,
                    created_at
                FROM placement_mock_test_results
                WHERE student_id = :student_id
                ORDER BY created_at DESC, id DESC
                LIMIT 10
                """
            ),
            {"student_id": student_id},
        ).mappings().all()
    except SQLAlchemyError:
        db.rollback()
        return []

    return [
        {
            "id": row["id"],
            "student_id": row["student_id"],
            "round": row["round_name"],
            "topic": row["topic"],
            "difficulty": row["difficulty"],
            "score": row["score"],
            "correct": row["correct_count"],
            "total": row["total_count"],
            "feedback": row["feedback"],
            "created_at": row["created_at"].isoformat()
            if row["created_at"]
            else None,
        }
        for row in rows
    ]


def _clean_practice_value(value, fallback: str) -> str:
    cleaned = (str(value or "").strip())[:120]
    return cleaned or fallback


def _practice_count(value, fallback: int, maximum: int) -> int:
    try:
        count = int(value)
    except (TypeError, ValueError):
        count = fallback
    return max(1, min(count, maximum))


def _mock_test_feedback(score: int, round_name: str, topic: str) -> str:
    if score >= 80:
        return f"Strong {round_name} readiness. Continue timed MCQ practice on {topic}."
    if score >= 50:
        return f"Moderate {round_name} readiness. Review incorrect MCQs and revise {topic}."
    return f"Needs support in {round_name}. Revise {topic} basics and attempt another mock test."


def ensure_mock_test_result_table(db: Session):
    db.execute(
        text(
            """
            CREATE TABLE IF NOT EXISTS placement_mock_test_results (
                id SERIAL PRIMARY KEY,
                student_id VARCHAR(80) NOT NULL,
                round_name VARCHAR(120) NOT NULL,
                topic VARCHAR(255) NOT NULL,
                difficulty VARCHAR(40) NOT NULL,
                score INTEGER NOT NULL DEFAULT 0,
                correct_count INTEGER NOT NULL DEFAULT 0,
                total_count INTEGER NOT NULL DEFAULT 0,
                feedback TEXT,
                questions_json TEXT,
                answers_json TEXT,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
            """
        )
    )


def ensure_placement_instruction_table(db: Session):
    db.execute(
        text(
            """
            CREATE TABLE IF NOT EXISTS placement_instruction_items (
                id SERIAL PRIMARY KEY,
                section VARCHAR(50) NOT NULL,
                title VARCHAR(255) NOT NULL,
                detail TEXT NOT NULL,
                video_title VARCHAR(255),
                video_url TEXT,
                pdf_title VARCHAR(255),
                pdf_file_name VARCHAR(255),
                pdf_url TEXT,
                sort_order INTEGER NOT NULL DEFAULT 0,
                is_active BOOLEAN NOT NULL DEFAULT TRUE,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
            """
        )
    )
    db.execute(text("ALTER TABLE placement_instruction_items ADD COLUMN IF NOT EXISTS section VARCHAR(50)"))
    db.execute(text("ALTER TABLE placement_instruction_items ADD COLUMN IF NOT EXISTS title VARCHAR(255)"))
    db.execute(text("ALTER TABLE placement_instruction_items ADD COLUMN IF NOT EXISTS detail TEXT"))
    db.execute(text("ALTER TABLE placement_instruction_items ADD COLUMN IF NOT EXISTS video_title VARCHAR(255)"))
    db.execute(text("ALTER TABLE placement_instruction_items ADD COLUMN IF NOT EXISTS video_url TEXT"))
    db.execute(text("ALTER TABLE placement_instruction_items ADD COLUMN IF NOT EXISTS pdf_title VARCHAR(255)"))
    db.execute(text("ALTER TABLE placement_instruction_items ADD COLUMN IF NOT EXISTS pdf_file_name VARCHAR(255)"))
    db.execute(text("ALTER TABLE placement_instruction_items ADD COLUMN IF NOT EXISTS pdf_url TEXT"))
    db.execute(text("ALTER TABLE placement_instruction_items ADD COLUMN IF NOT EXISTS sort_order INTEGER NOT NULL DEFAULT 0"))
    db.execute(text("ALTER TABLE placement_instruction_items ADD COLUMN IF NOT EXISTS is_active BOOLEAN NOT NULL DEFAULT TRUE"))
    db.execute(text("ALTER TABLE placement_instruction_items ADD COLUMN IF NOT EXISTS created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP"))
    db.execute(text("ALTER TABLE placement_instruction_items ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP"))


def ensure_parent_placement_alert_table(db: Session):
    db.execute(
        text(
            """
            CREATE TABLE IF NOT EXISTS parent_placement_alerts (
                id SERIAL PRIMARY KEY,
                student_id VARCHAR(80) NOT NULL,
                alert_text TEXT NOT NULL,
                priority VARCHAR(30) DEFAULT 'Medium',
                resolved BOOLEAN DEFAULT FALSE,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
            """
        )
    )


def get_parent_notifications(db: Session, student_id: str = "STU-1024"):
    ensure_parent_placement_alert_table(db)
    rows = db.execute(
        text(
            """
            SELECT id, student_id, alert_text, priority, resolved, created_at
            FROM parent_placement_alerts
            WHERE student_id = :student_id
            ORDER BY created_at DESC, id DESC
            LIMIT 50
            """
        ),
        {"student_id": student_id},
    ).mappings().all()

    return {
        "notifications": [
            {
                "id": row["id"],
                "student_id": row["student_id"],
                "title": "Placement Update",
                "message": row["alert_text"],
                "priority": row["priority"],
                "resolved": row["resolved"],
                "created_at": row["created_at"].isoformat()
                if row["created_at"]
                else None,
            }
            for row in rows
        ]
    }


def _company_name(db: Session, company_id: str):
    name = db.execute(
        text("SELECT name FROM placement_companies WHERE id = :company_id"),
        {"company_id": company_id},
    ).scalar_one_or_none()
    if name:
        return name

    for group in ("ongoing_companies", "upcoming_companies"):
        for company in PLACEMENT_DATA[group]:
            if company["id"] == company_id:
                return company["name"]

    return company_id


def _notify_parent_application_status(
    db: Session,
    *,
    student_id: str,
    company_id: str,
    applied: bool,
):
    ensure_parent_placement_alert_table(db)
    company_name = _company_name(db, company_id)
    action = "applied for" if applied else "cancelled the application for"
    priority = "High" if applied else "Medium"
    db.execute(
        text(
            """
            INSERT INTO parent_placement_alerts (
                student_id, alert_text, priority, resolved
            )
            VALUES (:student_id, :alert_text, :priority, FALSE)
            """
        ),
        {
            "student_id": student_id,
            "alert_text": (
                f"Student has {action} {company_name}. "
                "Open Placement Monitor to review application progress."
            ),
            "priority": priority,
        },
    )


def _notify_parent_mock_test_result(
    db: Session,
    *,
    student_id: str,
    round_name: str,
    topic: str,
    score: int,
):
    ensure_parent_placement_alert_table(db)
    priority = "High" if score < 50 else "Medium"
    db.execute(
        text(
            """
            INSERT INTO parent_placement_alerts (
                student_id, alert_text, priority, resolved
            )
            VALUES (:student_id, :alert_text, :priority, FALSE)
            """
        ),
        {
            "student_id": student_id,
            "alert_text": (
                f"Student completed a {round_name} mock test on {topic} "
                f"with {score}%. Open Placement Monitor for the report."
            ),
            "priority": priority,
        },
    )


def get_admin_placement_access(db: Session):
    ensure_placement_instruction_table(db)
    rows = db.execute(
        text(
            """
            SELECT
                id,
                section,
                title,
                detail,
                video_title,
                video_url,
                pdf_title,
                pdf_file_name,
                pdf_url,
                sort_order,
                is_active
            FROM placement_instruction_items
            WHERE is_active = TRUE
            ORDER BY section, sort_order, id
            """
        )
    ).mappings().all()

    return {
        "interview_prep": [
            dict(row) for row in rows if row["section"] == "interview_prep"
        ],
        "interview_details": [
            dict(row) for row in rows if row["section"] == "interview_details"
        ],
    }


def create_admin_placement_access(db: Session, payload: dict):
    try:
        section = payload.get("section")
        title = (payload.get("title") or "").strip()
        detail = (payload.get("detail") or "").strip()
        video_title = (payload.get("video_title") or "").strip()
        video_url = (payload.get("video_url") or "").strip()
        pdf_title = (payload.get("pdf_title") or "").strip()
        pdf_file_name = (payload.get("pdf_file_name") or "").strip()
        pdf_url = (payload.get("pdf_url") or "").strip()

        if section not in {"interview_prep", "interview_details"}:
            return {"success": False, "message": "Invalid placement section"}
        if not title or not detail:
            return {"success": False, "message": "Title and detail are required"}

        ensure_placement_instruction_table(db)
        sort_order = db.execute(
            text(
                """
                SELECT COALESCE(MAX(sort_order), 0) + 1
                FROM placement_instruction_items
                WHERE section = :section
                """
            ),
            {"section": section},
        ).scalar_one()
        row = db.execute(
            text(
                """
                INSERT INTO placement_instruction_items (
                    section,
                    title,
                    detail,
                    video_title,
                    video_url,
                    pdf_title,
                    pdf_file_name,
                    pdf_url,
                    sort_order
                )
                VALUES (
                    :section,
                    :title,
                    :detail,
                    :video_title,
                    :video_url,
                    :pdf_title,
                    :pdf_file_name,
                    :pdf_url,
                    :sort_order
                )
                RETURNING
                    id,
                    section,
                    title,
                    detail,
                    video_title,
                    video_url,
                    pdf_title,
                    pdf_file_name,
                    pdf_url,
                    sort_order,
                    is_active
                """
            ),
            {
                "section": section,
                "title": title,
                "detail": detail,
                "video_title": video_title or None,
                "video_url": video_url or None,
                "pdf_title": pdf_title or None,
                "pdf_file_name": pdf_file_name or None,
                "pdf_url": pdf_url or None,
                "sort_order": sort_order,
            },
        ).mappings().first()
        db.commit()
        return {"success": True, "item": dict(row)}
    except SQLAlchemyError as exc:
        db.rollback()
        return {"success": False, "message": f"Database save failed: {exc}"}


def delete_admin_placement_access(db: Session, item_id: int):
    ensure_placement_instruction_table(db)
    row = db.execute(
        text(
            """
            UPDATE placement_instruction_items
            SET is_active = FALSE,
                updated_at = CURRENT_TIMESTAMP
            WHERE id = :item_id
            RETURNING id
            """
        ),
        {"item_id": item_id},
    ).first()
    db.commit()

    return {
        "success": row is not None,
        "id": item_id,
    }


def set_company_application(
    company_id: str,
    applied: bool,
    db: Session | None = None,
    student_id: str = "STU-1024",
):
    if db is not None:
        try:
            existing = db.execute(
                text("SELECT 1 FROM placement_companies WHERE id = :company_id"),
                {"company_id": company_id},
            ).first()
            if existing is None:
                return {
                    "success": False,
                    "company_id": company_id,
                    "applied": applied,
                }

            db.execute(
                text(
                    """
                    INSERT INTO placement_student_applications (
                        student_id, company_id, applied, applied_at, cancelled_at
                    )
                    VALUES (
                        :student_id,
                        :company_id,
                        :applied,
                        CASE WHEN :applied THEN CURRENT_TIMESTAMP ELSE NULL END,
                        CASE WHEN :applied THEN NULL ELSE CURRENT_TIMESTAMP END
                    )
                    ON CONFLICT (student_id, company_id) DO UPDATE SET
                        applied = EXCLUDED.applied,
                        applied_at = CASE
                            WHEN EXCLUDED.applied THEN CURRENT_TIMESTAMP
                            ELSE placement_student_applications.applied_at
                        END,
                        cancelled_at = CASE
                            WHEN EXCLUDED.applied THEN NULL
                            ELSE CURRENT_TIMESTAMP
                        END,
                        updated_at = CURRENT_TIMESTAMP
                    """
                ),
                {
                    "student_id": student_id,
                    "company_id": company_id,
                    "applied": applied,
                },
            )
            _notify_parent_application_status(
                db,
                student_id=student_id,
                company_id=company_id,
                applied=applied,
            )
            db.commit()
            return {
                "success": True,
                "company_id": company_id,
                "applied": applied,
            }
        except SQLAlchemyError:
            db.rollback()

    for group in ("ongoing_companies", "upcoming_companies"):
        for company in PLACEMENT_DATA[group]:
            if company["id"] == company_id:
                company["applied"] = applied
                return {
                    "success": True,
                    "company_id": company_id,
                    "applied": applied,
                }

    return {
        "success": False,
        "company_id": company_id,
        "applied": applied,
    }


def upload_company_resume(
    company_id: str,
    file_name: str,
    upload_type: str = "pdf",
    source: str = "Computer / PC",
    link: str | None = None,
    local_path: str | None = None,
    db: Session | None = None,
    student_id: str = "STU-1024",
):
    resume_url = f"/api/student/placement/{company_id}/resume/{file_name}"
    if db is not None:
        try:
            existing = db.execute(
                text("SELECT 1 FROM placement_companies WHERE id = :company_id"),
                {"company_id": company_id},
            ).first()
            if existing is None:
                return {
                    "success": False,
                    "company_id": company_id,
                    "file_name": file_name,
                    "upload_type": upload_type,
                    "source": source,
                    "link": link,
                    "local_path": local_path,
                }

            db.execute(
                text(
                    """
                    INSERT INTO placement_resume_uploads (
                        student_id,
                        company_id,
                        file_name,
                        upload_type,
                        source,
                        link,
                        local_path,
                        resume_url
                    )
                    VALUES (
                        :student_id,
                        :company_id,
                        :file_name,
                        :upload_type,
                        :source,
                        :link,
                        :local_path,
                        :resume_url
                    )
                    ON CONFLICT (student_id, company_id) DO UPDATE SET
                        file_name = EXCLUDED.file_name,
                        upload_type = EXCLUDED.upload_type,
                        source = EXCLUDED.source,
                        link = EXCLUDED.link,
                        local_path = EXCLUDED.local_path,
                        resume_url = EXCLUDED.resume_url,
                        updated_at = CURRENT_TIMESTAMP
                    """
                ),
                {
                    "student_id": student_id,
                    "company_id": company_id,
                    "file_name": file_name,
                    "upload_type": upload_type,
                    "source": source,
                    "link": link,
                    "local_path": local_path,
                    "resume_url": resume_url,
                },
            )
            db.commit()
            return {
                "success": True,
                "company_id": company_id,
                "file_name": file_name,
                "upload_type": upload_type,
                "source": source,
                "link": link,
                "local_path": local_path,
                "resume_url": resume_url,
            }
        except SQLAlchemyError:
            db.rollback()

    for group in ("ongoing_companies", "upcoming_companies"):
        for company in PLACEMENT_DATA[group]:
            if company["id"] == company_id:
                company["resume_file"] = file_name
                company["resume_upload_type"] = upload_type
                company["resume_source"] = source
                company["resume_link"] = link
                company["resume_local_path"] = local_path
                company["resume_url"] = resume_url
                return {
                    "success": True,
                    "company_id": company_id,
                    "file_name": file_name,
                    "upload_type": upload_type,
                    "source": source,
                    "link": link,
                    "local_path": local_path,
                    "resume_url": company["resume_url"],
                }

    return {
        "success": False,
        "company_id": company_id,
        "file_name": file_name,
        "upload_type": upload_type,
        "source": source,
        "link": link,
        "local_path": local_path,
    }


def delete_company_resume(
    company_id: str,
    db: Session | None = None,
    student_id: str = "STU-1024",
):
    if db is not None:
        try:
            result = db.execute(
                text(
                    """
                    DELETE FROM placement_resume_uploads
                    WHERE student_id = :student_id AND company_id = :company_id
                    """
                ),
                {"student_id": student_id, "company_id": company_id},
            )
            db.commit()
            return {
                "success": result.rowcount > 0,
                "company_id": company_id,
                "deleted": result.rowcount > 0,
            }
        except SQLAlchemyError:
            db.rollback()

    for group in ("ongoing_companies", "upcoming_companies"):
        for company in PLACEMENT_DATA[group]:
            if company["id"] == company_id:
                had_resume = "resume_file" in company
                for key in (
                    "resume_file",
                    "resume_upload_type",
                    "resume_source",
                    "resume_link",
                    "resume_local_path",
                    "resume_url",
                ):
                    company.pop(key, None)
                return {
                    "success": had_resume,
                    "company_id": company_id,
                    "deleted": had_resume,
                }

    return {
        "success": False,
        "company_id": company_id,
        "deleted": False,
    }


def save_ai_resume(
    details: dict,
    resume_text: str,
    db: Session | None = None,
    student_id: str = "STU-1024",
    file_name: str | None = None,
    downloaded: bool = False,
):
    if db is None:
        return

    try:
        db.execute(
            text(
                """
                INSERT INTO placement_ai_resumes (
                    student_id,
                    name,
                    target_role,
                    skills,
                    projects,
                    education,
                    certifications,
                    resume_text,
                    file_name,
                    downloaded_at
                )
                VALUES (
                    :student_id,
                    :name,
                    :target_role,
                    :skills,
                    :projects,
                    :education,
                    :certifications,
                    :resume_text,
                    :file_name,
                    CASE WHEN :downloaded THEN CURRENT_TIMESTAMP ELSE NULL END
                )
                """
            ),
            {
                "student_id": student_id,
                "name": details.get("name") or "",
                "target_role": details.get("target_role") or "",
                "skills": details.get("skills") or "",
                "projects": details.get("projects") or "",
                "education": details.get("education") or "",
                "certifications": details.get("certifications") or "",
                "resume_text": resume_text,
                "file_name": file_name,
                "downloaded": downloaded,
            },
        )
        db.commit()
    except SQLAlchemyError:
        db.rollback()


def build_ai_resume(details: dict):
    name = details.get("name") or "Student Name"
    target_role = details.get("target_role") or "Software Developer Trainee"
    skills = details.get("skills") or "Flutter, Python, SQL, REST APIs, Git"
    projects = (
        details.get("projects")
        or "Academic ERP app, API connected dashboard, responsive mobile screens"
    )
    education = details.get("education") or "Course / Degree, Institute Name"
    certifications = details.get("certifications") or "Relevant certifications and workshops"

    resume = (
        f"{name}\n"
        f"{target_role}\n\n"
        "Professional Summary\n"
        f"Motivated {target_role} with hands-on practice in {skills}. "
        "Strong interest in building reliable applications, learning quickly, "
        "and contributing to team delivery.\n\n"
        "Skills\n"
        f"{skills}\n\n"
        "Projects\n"
        f"{projects}\n\n"
        "Education\n"
        f"{education}\n\n"
        "Certifications\n"
        f"{certifications}"
    )

    return {
        "success": True,
        "resume": resume,
    }


def _get_placement_data_from_db(db: Session, student_id: str = "STU-1024"):
    ensure_placement_instruction_table(db)
    companies = db.execute(
        text(
            """
            SELECT
                pc.id,
                pc.name,
                pc.status,
                pc.drive_date_text,
                pc.package_text,
                pc.job_description,
                pc.color,
                COALESCE(psa.applied, FALSE) AS applied,
                pru.file_name AS resume_file,
                pru.upload_type AS resume_upload_type,
                pru.source AS resume_source,
                pru.link AS resume_link,
                pru.local_path AS resume_local_path,
                pru.resume_url AS resume_url
            FROM placement_companies pc
            LEFT JOIN placement_student_applications psa
                ON psa.company_id = pc.id AND psa.student_id = :student_id
            LEFT JOIN placement_resume_uploads pru
                ON pru.company_id = pc.id AND pru.student_id = :student_id
            WHERE pc.is_active = TRUE
            ORDER BY pc.sort_order, pc.name
            """
        ),
        {"student_id": student_id},
    ).mappings().all()

    roles = db.execute(
        text(
            """
            SELECT company_id, role_name
            FROM placement_company_roles
            ORDER BY company_id, sort_order, role_name
            """
        )
    ).mappings().all()
    rounds = db.execute(
        text(
            """
            SELECT company_id, round_title
            FROM placement_interview_rounds
            ORDER BY company_id, sort_order, round_title
            """
        )
    ).mappings().all()

    roles_by_company: dict[str, list[str]] = {}
    for role in roles:
        roles_by_company.setdefault(role["company_id"], []).append(role["role_name"])

    rounds_by_company: dict[str, list[str]] = {}
    for item in rounds:
        rounds_by_company.setdefault(item["company_id"], []).append(item["round_title"])

    ongoing = []
    upcoming = []
    for company in companies:
        item = {
            "id": company["id"],
            "name": company["name"],
            "status": company["status"],
            "date": company["drive_date_text"],
            "roles": roles_by_company.get(company["id"], []),
            "package": company["package_text"],
            "job_description": company["job_description"],
            "rounds": rounds_by_company.get(company["id"], []),
            "color": company["color"],
            "applied": company["applied"],
        }
        if company["resume_file"]:
            item["resume_file"] = company["resume_file"]
            item["resume_upload_type"] = company["resume_upload_type"]
            item["resume_source"] = company["resume_source"]
            item["resume_link"] = company["resume_link"]
            item["resume_local_path"] = company["resume_local_path"]
            item["resume_url"] = company["resume_url"]

        if company["status"].lower() == "ongoing":
            ongoing.append(item)
        else:
            upcoming.append(item)

    max_rounds = max((len(company["rounds"]) for company in ongoing + upcoming), default=4)
    access = get_admin_placement_access(db)
    interview_prep = access["interview_prep"] or PLACEMENT_DATA["interview_prep"]
    interview_details = (
        access["interview_details"] or PLACEMENT_DATA["interview_details"]
    )

    return {
        **PLACEMENT_DATA,
        "stats": {
            "ongoing": len(ongoing),
            "upcoming": len(upcoming),
            "rounds_avg": max_rounds,
        },
        "ongoing_companies": ongoing,
        "upcoming_companies": upcoming,
        "interview_prep": interview_prep,
        "interview_details": interview_details,
    }
