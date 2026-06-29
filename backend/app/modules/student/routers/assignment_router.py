from fastapi import APIRouter, File, Form, UploadFile

router = APIRouter(prefix="/student")


@router.post("/submit-assignment")
async def submit_assignment_upload(
    assignment_id: str = Form(...),
    student_id: str = Form(...),
    file: UploadFile = File(...),
):
    return {
        "success": True,
        "message": f"Assignment {assignment_id} submitted by student {student_id}",
        "file_name": file.filename,
    }


@router.post("/submit-assignment/{assignment_id}")
def submit_assignment(assignment_id: int):

    return {
        "success": True,
        "message": f"Assignment {assignment_id} submitted"
    }
