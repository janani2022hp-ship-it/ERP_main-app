from datetime import date

from sqlalchemy import text
from sqlalchemy.exc import SQLAlchemyError
from sqlalchemy.orm import Session


INTERVIEW_SYLLABUS_FILES = [
    {
        "id": "aptitude-basics",
        "title": "Aptitude Round Syllabus",
        "file_name": "aptitude-round-syllabus.pdf",
        "url": "https://example.com/syllabus/aptitude-round-syllabus.pdf",
        "uploaded_by": "Admin",
        "uploaded_on": "12 Jun 2026",
        "description": "Quantitative aptitude, logical reasoning, verbal ability, and practice topics.",
    },
    {
        "id": "technical-interview",
        "title": "Technical Interview Syllabus",
        "file_name": "technical-interview-syllabus.pdf",
        "url": "https://example.com/syllabus/technical-interview-syllabus.pdf",
        "uploaded_by": "Admin",
        "uploaded_on": "12 Jun 2026",
        "description": "Programming basics, SQL, APIs, projects, Git, and framework fundamentals.",
    },
]


def ensure_interview_syllabus_table(db: Session):
    db.execute(
        text(
            """
            CREATE TABLE IF NOT EXISTS interview_syllabus_files (
                id VARCHAR(160) PRIMARY KEY,
                title VARCHAR(255) NOT NULL,
                file_name VARCHAR(255) NOT NULL,
                url TEXT,
                uploaded_by VARCHAR(120) NOT NULL DEFAULT 'Admin',
                uploaded_on VARCHAR(40) NOT NULL,
                description TEXT,
                is_active BOOLEAN NOT NULL DEFAULT TRUE,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
            """
        )
    )


def get_interview_syllabus_files(db: Session | None = None):
    if db is not None:
        try:
            ensure_interview_syllabus_table(db)
            rows = db.execute(
                text(
                    """
                    SELECT
                        id,
                        title,
                        file_name,
                        url,
                        uploaded_by,
                        uploaded_on,
                        description
                    FROM interview_syllabus_files
                    WHERE is_active = TRUE
                    ORDER BY created_at DESC, title
                    """
                )
            ).mappings().all()
            return {
                "success": True,
                "files": [_row_to_file(row) for row in rows],
            }
        except SQLAlchemyError:
            db.rollback()

    return {
        "success": True,
        "files": INTERVIEW_SYLLABUS_FILES,
    }


def upload_interview_syllabus(payload: dict, db: Session | None = None):
    title = payload.get("title") or "Interview Preparation Syllabus"
    file_name = payload.get("file_name") or f"{title.lower().replace(' ', '-')}.pdf"
    url = payload.get("url") or ""
    description = payload.get("description") or "Interview preparation syllabus PDF uploaded by admin."
    file_id = file_name.lower().replace(" ", "-")
    item = {
        "id": file_id,
        "title": title,
        "file_name": file_name,
        "url": url,
        "uploaded_by": "Admin",
        "uploaded_on": date.today().strftime("%d %b %Y"),
        "description": description,
    }

    if db is not None:
        try:
            ensure_interview_syllabus_table(db)
            db.execute(
                text(
                    """
                    INSERT INTO interview_syllabus_files (
                        id,
                        title,
                        file_name,
                        url,
                        uploaded_by,
                        uploaded_on,
                        description,
                        is_active
                    )
                    VALUES (
                        :id,
                        :title,
                        :file_name,
                        :url,
                        :uploaded_by,
                        :uploaded_on,
                        :description,
                        TRUE
                    )
                    ON CONFLICT (id) DO UPDATE SET
                        title = EXCLUDED.title,
                        file_name = EXCLUDED.file_name,
                        url = EXCLUDED.url,
                        uploaded_by = EXCLUDED.uploaded_by,
                        uploaded_on = EXCLUDED.uploaded_on,
                        description = EXCLUDED.description,
                        is_active = TRUE,
                        updated_at = CURRENT_TIMESTAMP
                    """
                ),
                item,
            )
            db.commit()
            return {
                "success": True,
                "file": item,
            }
        except SQLAlchemyError:
            db.rollback()

    INTERVIEW_SYLLABUS_FILES.insert(0, item)
    return {
        "success": True,
        "file": item,
    }


def delete_interview_syllabus(file_id: str, db: Session | None = None):
    if db is not None:
        try:
            ensure_interview_syllabus_table(db)
            result = db.execute(
                text(
                    """
                    UPDATE interview_syllabus_files
                    SET is_active = FALSE,
                        updated_at = CURRENT_TIMESTAMP
                    WHERE id = :file_id
                    """
                ),
                {"file_id": file_id},
            )
            db.commit()
            return {
                "success": result.rowcount > 0,
                "id": file_id,
            }
        except SQLAlchemyError:
            db.rollback()

    global INTERVIEW_SYLLABUS_FILES
    before_count = len(INTERVIEW_SYLLABUS_FILES)
    INTERVIEW_SYLLABUS_FILES = [
        file for file in INTERVIEW_SYLLABUS_FILES if file.get("id") != file_id
    ]

    return {
        "success": len(INTERVIEW_SYLLABUS_FILES) < before_count,
        "id": file_id,
    }


def _row_to_file(row):
    return {
        "id": row["id"],
        "title": row["title"],
        "file_name": row["file_name"],
        "url": row["url"] or "",
        "uploaded_by": row["uploaded_by"],
        "uploaded_on": row["uploaded_on"],
        "description": row["description"] or "",
    }
