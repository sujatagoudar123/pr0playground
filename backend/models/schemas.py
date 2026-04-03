from pydantic import BaseModel
from typing import Optional, List

class ChatRequest(BaseModel):
    message: str
    skill: str = "pr_monitoring"
    sources: List[str] = ["alphametricx"]
    output_format: str = "chat"
    conversation_id: Optional[str] = None
    history: List[dict] = []

class ChatResponse(BaseModel):
    reply: str
    sources_used: List[str] = []
    skill: str = ""
    charts: Optional[List[dict]] = None

class ExportRequest(BaseModel):
    content: str
    format: str = "html"
    title: str = "PR Intelligence Report"
