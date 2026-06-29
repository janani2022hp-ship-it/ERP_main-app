from pydantic import BaseModel, Field


class PushTokenRegisterRequest(BaseModel):
    token: str = Field(min_length=10)
    platform: str = "unknown"
    role: str | None = None
    user_id: str | None = None
    device_id: str | None = None


class PushTokenUnregisterRequest(BaseModel):
    token: str = Field(min_length=10)


class PushMessageRequest(BaseModel):
    title: str = Field(min_length=1, max_length=120)
    body: str = Field(min_length=1, max_length=500)
    role: str | None = None
    user_id: str | None = None
    token: str | None = None
    data: dict[str, str] | None = None
