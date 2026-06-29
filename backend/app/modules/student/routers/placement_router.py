from fastapi import APIRouter, Depends, Response
from pydantic import BaseModel
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.modules.student.services.placement_service import (
    build_ai_resume,
    delete_company_resume,
    generate_interview_questions,
    generate_interview_quiz,
    get_placement_data,
    save_ai_resume,
    set_company_application,
    submit_mock_test_result,
    upload_company_resume,
)
from app.modules.student.services.interview_syllabus_service import (
    get_interview_syllabus_files,
)

router = APIRouter(
    prefix="/student",
    tags=["Student Placement"],
)


class ResumeUploadRequest(BaseModel):
    file_name: str
    upload_type: str = "pdf"
    source: str = "Computer / PC"
    link: str | None = None
    local_path: str | None = None


class AiResumeRequest(BaseModel):
    name: str = ""
    target_role: str = ""
    skills: str = ""
    projects: str = ""
    education: str = ""
    certifications: str = ""


class AiPracticeRequest(BaseModel):
    round: str = "Technical"
    topic: str = "student projects"
    difficulty: str = "Medium"
    count: int = 6


class MockTestSubmitRequest(BaseModel):
    round: str = "Technical"
    topic: str = "student projects"
    difficulty: str = "Medium"
    quiz: list[dict] = []
    answers: dict = {}


@router.get("/placement")
def student_placement(db: Session = Depends(get_db)):
    return get_placement_data(db)


@router.post("/placement/{company_id}/apply")
def apply_for_company(company_id: str, db: Session = Depends(get_db)):
    return set_company_application(company_id, True, db)


@router.post("/placement/{company_id}/cancel")
def cancel_company_application(company_id: str, db: Session = Depends(get_db)):
    return set_company_application(company_id, False, db)


@router.post("/placement/{company_id}/resume")
def upload_resume(
    company_id: str,
    payload: ResumeUploadRequest,
    db: Session = Depends(get_db),
):
    return upload_company_resume(
        company_id,
        payload.file_name,
        upload_type=payload.upload_type,
        source=payload.source,
        link=payload.link,
        local_path=payload.local_path,
        db=db,
    )


@router.delete("/placement/{company_id}/resume")
def delete_resume(company_id: str, db: Session = Depends(get_db)):
    return delete_company_resume(company_id, db)


@router.get("/placement/{company_id}/resume/{file_name}")
def download_resume(company_id: str, file_name: str):
    pdf = _simple_resume_pdf(company_id, file_name)
    return Response(
        content=pdf,
        media_type="application/pdf",
        headers={"Content-Disposition": f'attachment; filename="{file_name}"'},
    )


@router.get("/placement/resume/templates/{template_id}/download")
def download_resume_template(template_id: str):
    file_name = f"{template_id}-resume-template.pdf"
    pdf = _resume_template_pdf(template_id, file_name)
    return Response(
        content=pdf,
        media_type="application/pdf",
        headers={"Content-Disposition": f'attachment; filename="{file_name}"'},
    )


@router.post("/placement/resume/ai-build")
def ai_resume_builder(payload: AiResumeRequest, db: Session = Depends(get_db)):
    details = payload.model_dump()
    result = build_ai_resume(details)
    save_ai_resume(details, result["resume"], db)
    return result


@router.post("/placement/resume/ai-build/download")
def download_ai_resume(payload: AiResumeRequest, db: Session = Depends(get_db)):
    details = payload.model_dump()
    resume = build_ai_resume(details)["resume"]
    file_name = _resume_file_name(details.get("name") or "student")
    save_ai_resume(details, resume, db, file_name=file_name, downloaded=True)
    pdf = _build_resume_pdf(file_name, resume.splitlines())
    return Response(
        content=pdf,
        media_type="application/pdf",
        headers={"Content-Disposition": f'attachment; filename="{file_name}"'},
    )


@router.post("/placement/interview/questions")
def ai_interview_questions(payload: AiPracticeRequest):
    return generate_interview_questions(payload.model_dump())


@router.post("/placement/interview/quiz")
def ai_interview_quiz(payload: AiPracticeRequest):
    return generate_interview_quiz(payload.model_dump())


@router.post("/placement/interview/mock-test/submit")
def submit_ai_mock_test(
    payload: MockTestSubmitRequest,
    db: Session = Depends(get_db),
):
    return submit_mock_test_result(payload.model_dump(), db)


@router.get("/placement/resources/pdf/{file_name}")
def placement_resource_pdf(file_name: str):
    pdf = _build_resume_pdf(
        file_name,
        [
            file_name,
            "Placement Hub resource",
            "This PDF is available to students from interview preparation.",
            "Replace this generated file with uploaded storage when ready.",
        ],
    )
    return Response(
        content=pdf,
        media_type="application/pdf",
        headers={"Content-Disposition": f'inline; filename="{file_name}"'},
    )


@router.get("/profile/interview-syllabus")
def student_interview_syllabus(db: Session = Depends(get_db)):
    return get_interview_syllabus_files(db)


def _simple_resume_pdf(company_id: str, file_name: str) -> bytes:
    return _build_resume_pdf(
        file_name,
        [
            f"Resume: {file_name}",
            f"Company: {company_id}",
            "Uploaded resume PDF placeholder.",
            "Connect file storage to serve the original file.",
        ],
    )


def _resume_template_pdf(template_id: str, file_name: str) -> bytes:
    templates = {
        "developer-showcase": [
            "Developer Showcase Resume Template",
            "Name | Phone | Email | LinkedIn | GitHub | Portfolio",
            "Professional Summary",
            "Technical Skills: Languages, Frameworks, Databases, Tools",
            "Featured Project: Problem, tech stack, APIs, database, result",
            "Second Project: UI, state management, testing, deployment",
            "Training / Internship",
            "Education and Certifications",
        ],
        "campus-premium": [
            "Campus Premium Resume Template",
            "Name | Contact | Email | Location",
            "Placement Objective",
            "Core Strengths",
            "Skills and Tools",
            "Academic Projects",
            "Course / Training Details",
            "Achievements, Workshops, and Certifications",
        ],
        "internship-portfolio": [
            "Internship Portfolio Resume Template",
            "Name | Role Target | Portfolio | GitHub",
            "Profile Snapshot",
            "Portfolio Projects",
            "Internship Readiness Skills",
            "Certifications and Badges",
            "Education",
            "Availability and Preferred Role",
        ],
        "data-analyst-pro": [
            "Data Analyst Pro Resume Template",
            "Name | Email | Phone | LinkedIn",
            "Analytics Summary",
            "Skills: Python, SQL, Excel, Power BI, Statistics",
            "Dashboard Project",
            "Data Cleaning / Reporting Project",
            "Education",
            "Certifications",
        ],
    }
    lines = templates.get(template_id, templates["developer-showcase"])
    return _build_resume_pdf(file_name, lines)


def _build_resume_pdf(file_name: str, lines: list[str]) -> bytes:
    title = _pdf_escape(file_name)
    escaped_lines = [_pdf_escape(line) for line in lines]
    stream = (
        "BT\n"
        "/F1 18 Tf\n"
        "72 740 Td\n"
        f"({title}) Tj\n"
        "/F1 12 Tf\n"
        "0 -30 Td\n"
    )
    for line in escaped_lines:
        stream += f"({line}) Tj\n0 -22 Td\n"
    stream += "ET"
    objects = [
        "<< /Type /Catalog /Pages 2 0 R >>",
        "<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
        "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] "
        "/Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>",
        "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>",
        f"<< /Length {len(stream.encode('latin-1'))} >>\nstream\n{stream}\nendstream",
    ]
    pdf = "%PDF-1.4\n"
    offsets = [0]
    for index, obj in enumerate(objects, start=1):
        offsets.append(len(pdf.encode("latin-1")))
        pdf += f"{index} 0 obj\n{obj}\nendobj\n"
    xref_at = len(pdf.encode("latin-1"))
    pdf += f"xref\n0 {len(objects) + 1}\n0000000000 65535 f \n"
    for offset in offsets[1:]:
        pdf += f"{offset:010d} 00000 n \n"
    pdf += (
        f"trailer\n<< /Size {len(objects) + 1} /Root 1 0 R >>\n"
        f"startxref\n{xref_at}\n%%EOF\n"
    )
    return pdf.encode("latin-1")


def _pdf_escape(value: str) -> str:
    return value.replace("\\", "\\\\").replace("(", "\\(").replace(")", "\\)")


def _resume_file_name(name: str) -> str:
    safe = "".join(
        char.lower() if char.isalnum() else "-"
        for char in name.strip()
    ).strip("-")
    return f"{safe or 'student'}-ai-resume.pdf"
