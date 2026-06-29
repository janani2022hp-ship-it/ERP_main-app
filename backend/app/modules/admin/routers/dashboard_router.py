from pathlib import Path
from uuid import uuid4

from fastapi import APIRouter, Depends, File, Form, HTTPException, Query, Request, UploadFile
from pydantic import BaseModel
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.modules.admin.services.ai_analytics_service import get_admin_ai_analytics
from app.modules.admin.services.dashboard_service import get_admin_dashboard_data
from app.modules.admin.services.franchise_service import get_franchise_management_data
from app.modules.profiles.profile_service import get_admin_profile
from app.modules.student.services.interview_syllabus_service import (
    delete_interview_syllabus,
    get_interview_syllabus_files,
    upload_interview_syllabus,
)
from app.modules.student.services.placement_service import (
    create_admin_placement_access,
    delete_admin_placement_access,
    get_admin_placement_access,
)

router = APIRouter(prefix="/admin", tags=["Admin Dashboard"])

UPLOAD_ROOT = Path(__file__).resolve().parents[5] / "uploads"
UPLOAD_ROOT.mkdir(parents=True, exist_ok=True)


class InterviewSyllabusUploadRequest(BaseModel):
    title: str
    file_name: str
    url: str = ""
    description: str = ""


class PlacementAccessRequest(BaseModel):
    section: str
    title: str
    detail: str
    video_title: str = ""
    video_url: str = ""
    pdf_title: str = ""
    pdf_file_name: str = ""
    pdf_url: str = ""


@router.get("/dashboard")
def admin_dashboard(db: Session = Depends(get_db)):
    return get_admin_dashboard_data(db)


@router.get("/profile")
def admin_profile(db: Session = Depends(get_db)):
    return get_admin_profile(db) or {}


@router.get("/ai-analytics")
def admin_ai_analytics(
    period: str = Query("month"),
    start_date: str = Query(""),
    end_date: str = Query(""),
    db: Session = Depends(get_db),
):
    return get_admin_ai_analytics(
        db,
        period=period,
        start_date=start_date,
        end_date=end_date,
    )


@router.get("/franchise-management")
def admin_franchise_management(
    period: str = Query("month"),
    start_date: str = Query(""),
    end_date: str = Query(""),
):
    return get_franchise_management_data(
        period=period,
        start_date=start_date,
        end_date=end_date,
    )


@router.get("/interview-syllabus")
def admin_interview_syllabus(db: Session = Depends(get_db)):
    return get_interview_syllabus_files(db)


@router.post("/interview-syllabus")
def admin_upload_interview_syllabus(
    payload: InterviewSyllabusUploadRequest,
    db: Session = Depends(get_db),
):
    return upload_interview_syllabus(payload.model_dump(), db)


@router.delete("/interview-syllabus/{file_id}")
def admin_delete_interview_syllabus(
    file_id: str,
    db: Session = Depends(get_db),
):
    return delete_interview_syllabus(file_id, db)


@router.get("/placement/access")
def admin_placement_access(db: Session = Depends(get_db)):
    return get_admin_placement_access(db)


@router.post("/placement/access")
async def admin_create_placement_access(
    request: Request,
    section: str = Form(...),
    title: str = Form(...),
    detail: str = Form(...),
    video_title: str = Form(""),
    video_url: str = Form(""),
    pdf_title: str = Form(""),
    pdf_file_name: str = Form(""),
    pdf_url: str = Form(""),
    video_file: UploadFile | None = File(None),
    pdf_file: UploadFile | None = File(None),
    db: Session = Depends(get_db),
):
    try:
        payload = {
            "section": section,
            "title": title,
            "detail": detail,
            "video_title": video_title,
            "video_url": video_url,
            "pdf_title": pdf_title,
            "pdf_file_name": pdf_file_name,
            "pdf_url": pdf_url,
        }

        if video_file is not None and video_file.filename:
            payload["video_url"] = await _save_uploaded_asset(
                request,
                video_file,
                "videos",
                allowed_extensions={".mp4", ".mov", ".avi", ".webm", ".mkv"},
            )
            payload["video_title"] = payload["video_title"] or video_file.filename

        if pdf_file is not None and pdf_file.filename:
            payload["pdf_url"] = await _save_uploaded_asset(
                request,
                pdf_file,
                "pdfs",
                allowed_extensions={".pdf"},
            )
            payload["pdf_file_name"] = payload["pdf_file_name"] or pdf_file.filename

        return create_admin_placement_access(db, payload)
    except HTTPException:
        raise
    except Exception as exc:
        raise HTTPException(status_code=500, detail=f"Placement upload failed: {exc}") from exc


async def _save_uploaded_asset(
    request: Request,
    upload: UploadFile,
    folder: str,
    allowed_extensions: set[str],
) -> str:
    if upload.filename is None:
        raise HTTPException(status_code=400, detail="Missing file name")

    file_ext = Path(upload.filename).suffix.lower()
    if file_ext not in allowed_extensions:
        raise HTTPException(
            status_code=400,
            detail=f"Unsupported file type: {upload.filename}",
        )

    asset_dir = UPLOAD_ROOT / folder
    asset_dir.mkdir(parents=True, exist_ok=True)

    unique_name = f"{uuid4().hex}{file_ext}"
    file_path = asset_dir / unique_name
    with file_path.open("wb") as target:
        while chunk := await upload.read(1024 * 1024):
            target.write(chunk)
    base_url = str(request.base_url).rstrip("/")
    return f"{base_url}/uploads/{folder}/{unique_name}"


@router.delete("/placement/access/{item_id}")
def admin_delete_placement_access(
    item_id: int,
    db: Session = Depends(get_db),
):
    return delete_admin_placement_access(db, item_id)
