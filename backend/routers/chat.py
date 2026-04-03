from fastapi import APIRouter, Request
from fastapi.responses import StreamingResponse, Response
from models.schemas import ChatRequest, ExportRequest
from services.llm_service import stream_llm
from services.export_service import export_html, export_pptx
from prompts.pr_prompts import SKILL_PROMPTS, FORMAT_INSTRUCTIONS, SYSTEM_BASE
import json

router = APIRouter(prefix="/api")

@router.post("/chat")
async def chat_stream(req: ChatRequest):
    skill_prompt = SKILL_PROMPTS.get(req.skill, SKILL_PROMPTS["pr_monitoring"])
    fmt_instruction = FORMAT_INSTRUCTIONS.get(req.output_format, FORMAT_INSTRUCTIONS["chat"])

    system = f"""{SYSTEM_BASE}

--- SKILL CONTEXT ---
{skill_prompt}

--- OUTPUT FORMAT ---
{fmt_instruction}

--- ACTIVE DATA SOURCES ---
{', '.join(req.sources)}
"""
    messages = []
    for h in req.history[-10:]:
        messages.append({"role": h.get("role", "user"), "content": h.get("content", "")})
    messages.append({"role": "user", "content": req.message})

    async def generate():
        async for token in stream_llm(system, messages):
            yield f"data: {json.dumps({'token': token})}\n\n"
        yield "data: [DONE]\n\n"

    return StreamingResponse(generate(), media_type="text/event-stream",
                             headers={"Cache-Control": "no-cache", "X-Accel-Buffering": "no"})

@router.post("/export")
async def export_content(req: ExportRequest):
    if req.format == "html":
        html = export_html(req.content, req.title)
        return Response(content=html, media_type="text/html",
                        headers={"Content-Disposition": f'attachment; filename="{req.title}.html"'})
    elif req.format == "pptx":
        buf = export_pptx(req.content, req.title)
        return Response(content=buf.read(), media_type="application/vnd.openxmlformats-officedocument.presentationml.presentation",
                        headers={"Content-Disposition": f'attachment; filename="{req.title}.pptx"'})
    elif req.format == "pdf":
        html = export_html(req.content, req.title)
        return Response(content=html, media_type="text/html",
                        headers={"Content-Disposition": f'attachment; filename="{req.title}_print.html"'})

@router.get("/health")
async def health():
    return {"status": "ok", "service": "AlphaMetricx PR Intelligence"}
