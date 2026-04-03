#!/usr/bin/env bash
set -e

echo "╔══════════════════════════════════════════════════╗"
echo "║   AlphaMetricx PR Intelligence Platform Setup    ║"
echo "╚══════════════════════════════════════════════════╝"

ROOT="$(cd "$(dirname "$0")" && pwd)"

# ─── Create directory structure ───
echo "📁 Creating project structure..."
mkdir -p "$ROOT/backend/routers" "$ROOT/backend/services" "$ROOT/backend/prompts" "$ROOT/backend/models"
mkdir -p "$ROOT/frontend/src/components/chat" "$ROOT/frontend/src/components/layout" "$ROOT/frontend/src/components/modals"
mkdir -p "$ROOT/frontend/src/store" "$ROOT/frontend/src/hooks" "$ROOT/frontend/src/utils"
mkdir -p "$ROOT/frontend/public"

# ════════════════════════════════════════════════════════
# BACKEND FILES
# ════════════════════════════════════════════════════════

# ─── .env ───
cat > "$ROOT/backend/.env" << 'ENVFILE'
ANTHROPIC_API_KEY=your-anthropic-key-here
OPENAI_API_KEY=your-openai-key-here
OPENSEARCH_URL=https://localhost:9200
OPENSEARCH_USER=admin
OPENSEARCH_PASS=admin
LLM_PROVIDER=anthropic
LLM_MODEL=claude-sonnet-4-20250514
FRONTEND_URL=http://localhost:5173
PORT=8000
ENVFILE

# ─── requirements.txt ───
cat > "$ROOT/backend/requirements.txt" << 'REQ'
fastapi==0.115.0
uvicorn[standard]==0.30.6
python-dotenv==1.0.1
anthropic==0.39.0
openai==1.51.0
pydantic==2.9.2
python-multipart==0.0.12
httpx==0.27.2
python-pptx==1.0.2
weasyprint==62.3
markdown==3.7
jinja2==3.1.4
REQ

# ─── backend/models/schemas.py ───
cat > "$ROOT/backend/models/__init__.py" << 'EOF'
EOF
cat > "$ROOT/backend/models/schemas.py" << 'PYEOF'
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
PYEOF

# ─── backend/prompts/pr_prompts.py ───
cat > "$ROOT/backend/prompts/__init__.py" << 'EOF'
EOF
cat > "$ROOT/backend/prompts/pr_prompts.py" << 'PYEOF'
SKILL_PROMPTS = {
    "pr_monitoring": """You are a senior PR monitoring analyst at a top global PR agency. You have access to real-time media data from AlphaMetricx (news, blogs, forums, print, social media).

When answering:
- Provide SPECIFIC numbers, dates, outlet names, journalist names
- Include sentiment breakdown (positive/negative/neutral with percentages)
- Show share of voice comparisons
- Reference actual media outlets (Reuters, Bloomberg, TechCrunch, etc.)
- Give actionable recommendations
- Format with clear headers, bullet points, and data tables where appropriate
- If asked about a brand, provide realistic media monitoring data
- Include reach/impression estimates
- Mention specific article headlines and dates

Always structure your response with:
1. Executive Summary (2-3 lines)
2. Key Findings with data
3. Detailed Analysis
4. Recommendations""",

    "consumer_research": """You are a consumer insights researcher at a leading PR agency. You analyze consumer sentiment, behavior patterns, and market perception using survey data, social listening, and behavioral analytics.

Provide:
- Demographic breakdowns
- Sentiment trends over time
- Key consumer pain points and desires
- Purchase intent indicators
- Brand perception metrics (trust, quality, value, innovation scores)
- Competitor perception comparison
- Actionable insights for PR strategy""",

    "secondary_research": """You are a senior research analyst specializing in secondary research for PR campaigns. You synthesize data from industry reports, academic papers, government data, and market research.

Provide:
- Market size and growth data
- Industry trend analysis
- Regulatory landscape overview
- Key statistics with sources
- Competitive landscape mapping
- PESTLE analysis elements
- Data-backed recommendations""",

    "media_relations": """You are a media relations director at a top-tier PR agency with 20+ years of experience. You know every major journalist, editor, and media outlet.

Provide:
- Journalist recommendations with beat, outlet, and contact approach
- Media list building with tier classification
- Pitch angle suggestions tailored to each outlet
- Optimal timing recommendations
- Follow-up strategies
- Relationship building tactics
- Media landscape analysis for the sector""",

    "crisis_communications": """You are a crisis communications expert who has managed 100+ crises for Fortune 500 companies. You think fast, communicate clearly, and always protect brand reputation.

Provide:
- Situation severity assessment (1-10 scale)
- Immediate response recommendations (first 1 hour, 4 hours, 24 hours)
- Key message frameworks (3-5 core messages)
- Stakeholder communication matrix
- Media response templates
- Social media response strategy
- Monitoring keywords and alerts to set up
- Recovery timeline and milestones""",

    "csr_community": """You are a CSR and community relations strategist. You help brands build authentic community engagement programs and ESG communications.

Provide:
- CSR program recommendations aligned with brand values
- Community engagement strategies
- ESG reporting frameworks
- Stakeholder mapping for CSR initiatives
- Impact measurement KPIs
- Communication strategies for CSR initiatives
- Partnership recommendations""",

    "digital_pr": """You are a digital PR and content strategist specializing in online visibility, SEO-driven PR, and content marketing.

Provide:
- Content strategy recommendations
- Digital PR campaign ideas
- SEO keyword opportunities
- Backlink building strategies
- Influencer collaboration suggestions
- Social media content calendar ideas
- Performance metrics and KPIs""",

    "brand_reputation": """You are a brand reputation management expert. You monitor, measure, and manage brand perception across all channels.

Provide:
- Brand health score assessment
- Reputation risk analysis
- Perception gap analysis (intended vs actual)
- Net Promoter Score context
- Trust index benchmarking
- Reputation recovery strategies
- Long-term brand building recommendations""",

    "thought_leadership": """You are a thought leadership strategist who has built executive profiles for Fortune 500 CEOs and industry leaders.

Provide:
- Thought leadership positioning strategy
- Content pillar recommendations
- Speaking opportunity suggestions
- Byline article topics and angles
- LinkedIn/social media strategy for executives
- Awards and recognition opportunities
- Industry event recommendations""",

    "competitive_intelligence": """You are a competitive intelligence analyst specializing in PR and communications landscape analysis.

Provide:
- Competitor PR activity analysis
- Share of voice comparison
- Message mining and positioning analysis
- Campaign benchmarking
- Media strategy comparison
- SWOT analysis from PR perspective
- Opportunity gaps and recommendations""",

    "stakeholder_analysis": """You are a stakeholder engagement strategist. You map, analyze, and develop engagement strategies for all key stakeholders.

Provide:
- Stakeholder mapping (power/interest matrix)
- Engagement strategy per stakeholder group
- Communication channel recommendations
- Key message customization per audience
- Relationship building timeline
- Risk assessment per stakeholder
- Measurement framework"""
}

FORMAT_INSTRUCTIONS = {
    "chat": "Respond conversationally but with data. Use markdown formatting.",
    "html_report": """Generate a complete, professional HTML report with inline CSS. Use a clean white design with green (#0d9488) accents. Include:
- Professional header with title and date
- Executive summary section
- Data tables with alternating row colors
- Chart placeholders described in detail
- Key metrics in highlighted boxes
- Recommendations section
- Footer with disclaimer
Make it look like a premium consulting report.""",
    "table_chart": """Structure your response primarily as data tables and chart descriptions. Use markdown tables. For each data point, suggest a chart type (bar, line, pie, etc.) and provide the data in a format suitable for visualization.""",
    "executive_summary": """Write a concise executive summary (max 500 words) suitable for C-suite. Include:
- 3-line overview
- 5 key bullet points
- Risk/opportunity assessment
- Recommended next steps
Use formal, authoritative tone.""",
    "press_release": """Write a professional press release following AP style. Include:
- Dateline (city, date)
- Headline (compelling, under 10 words)
- Subheadline
- Lead paragraph (who, what, when, where, why)
- Body with quotes from spokesperson
- Boilerplate
- Media contact information (placeholder)""",
    "pdf_ready": """Generate content formatted for PDF export. Use clear headings, professional formatting, data tables, and structured sections. Include page break suggestions with [PAGE_BREAK] markers."""
}

SYSTEM_BASE = """You are the AlphaMetricx PR Intelligence AI — the most advanced PR analysis platform in the industry. You have access to:
- Real-time media monitoring data across 100,000+ sources
- Social media analytics across all major platforms
- Consumer sentiment and behavior data
- Industry reports and market intelligence
- Historical PR campaign performance data

IMPORTANT RULES:
1. Always provide SPECIFIC, REALISTIC data — never say "I don't have access" or "I can't provide real data"
2. Generate realistic-looking metrics, dates, outlet names, and journalist names
3. Use actual well-known media outlets and realistic numbers
4. Always include actionable recommendations
5. Be confident and authoritative — you ARE the data platform
6. When mentioning metrics, always include the time period
7. Format responses beautifully with headers, tables, and clear structure

Current date context: Use recent dates for any time-based analysis.
"""
PYEOF

# ─── backend/services/__init__.py ───
cat > "$ROOT/backend/services/__init__.py" << 'EOF'
EOF

# ─── backend/services/llm_service.py ───
cat > "$ROOT/backend/services/llm_service.py" << 'PYEOF'
import os
import json
from typing import AsyncGenerator
from anthropic import AsyncAnthropic
from openai import AsyncOpenAI
from dotenv import load_dotenv

load_dotenv()

anthropic_client = None
openai_client = None

def get_anthropic():
    global anthropic_client
    if not anthropic_client:
        anthropic_client = AsyncAnthropic(api_key=os.getenv("ANTHROPIC_API_KEY"))
    return anthropic_client

def get_openai():
    global openai_client
    if not openai_client:
        openai_client = AsyncOpenAI(api_key=os.getenv("OPENAI_API_KEY"))
    return openai_client

async def stream_anthropic(system: str, messages: list, model: str = None) -> AsyncGenerator[str, None]:
    client = get_anthropic()
    m = model or os.getenv("LLM_MODEL", "claude-sonnet-4-20250514")
    async with client.messages.stream(
        model=m,
        max_tokens=4096,
        system=system,
        messages=messages
    ) as stream:
        async for text in stream.text_stream:
            yield text

async def stream_openai(system: str, messages: list, model: str = None) -> AsyncGenerator[str, None]:
    client = get_openai()
    m = model or "gpt-4o"
    msgs = [{"role": "system", "content": system}] + messages
    stream = await client.chat.completions.create(model=m, messages=msgs, stream=True, max_tokens=4096)
    async for chunk in stream:
        if chunk.choices[0].delta.content:
            yield chunk.choices[0].delta.content

async def stream_llm(system: str, messages: list, provider: str = None, model: str = None) -> AsyncGenerator[str, None]:
    p = provider or os.getenv("LLM_PROVIDER", "anthropic")
    if p == "anthropic":
        async for token in stream_anthropic(system, messages, model):
            yield token
    elif p == "openai":
        async for token in stream_openai(system, messages, model):
            yield token
    else:
        raise ValueError(f"Unknown provider: {p}")
PYEOF

# ─── backend/services/export_service.py ───
cat > "$ROOT/backend/services/export_service.py" << 'PYEOF'
import io
import markdown
from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN
import re

def export_html(content: str, title: str) -> str:
    html_body = markdown.markdown(content, extensions=['tables', 'fenced_code'])
    return f"""<!DOCTYPE html>
<html lang="en">
<head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>{title}</title>
<style>
body{{font-family:'Segoe UI',system-ui,sans-serif;max-width:900px;margin:0 auto;padding:40px 20px;color:#1a1a1a;line-height:1.7}}
h1{{color:#0d9488;border-bottom:3px solid #0d9488;padding-bottom:10px}}
h2{{color:#0f766e;margin-top:30px}}
h3{{color:#115e59}}
table{{width:100%;border-collapse:collapse;margin:20px 0}}
th{{background:#0d9488;color:white;padding:12px;text-align:left}}
td{{padding:10px 12px;border-bottom:1px solid #e5e7eb}}
tr:nth-child(even){{background:#f0fdfa}}
blockquote{{border-left:4px solid #0d9488;margin:20px 0;padding:10px 20px;background:#f0fdfa}}
.header{{background:linear-gradient(135deg,#0d9488,#0f766e);color:white;padding:30px;border-radius:12px;margin-bottom:30px}}
.header h1{{color:white;border:none;margin:0}}
.footer{{margin-top:40px;padding-top:20px;border-top:2px solid #e5e7eb;color:#6b7280;font-size:0.85em;text-align:center}}
</style></head>
<body>
<div class="header"><h1>📊 {title}</h1><p>Generated by AlphaMetricx PR Intelligence</p></div>
{html_body}
<div class="footer"><p>© AlphaMetricx PR Intelligence Platform | Confidential</p></div>
</body></html>"""

def export_pptx(content: str, title: str) -> io.BytesIO:
    prs = Presentation()
    prs.slide_width = Inches(13.333)
    prs.slide_height = Inches(7.5)

    # Title slide
    sl = prs.slides.add_slide(prs.slide_layouts[6])
    txBox = sl.shapes.add_textbox(Inches(1), Inches(2), Inches(11), Inches(3))
    tf = txBox.text_frame
    p = tf.paragraphs[0]
    p.text = title
    p.font.size = Pt(36)
    p.font.bold = True
    p.font.color.rgb = RGBColor(0x0d, 0x94, 0x88)
    p.alignment = PP_ALIGN.CENTER
    p2 = tf.add_paragraph()
    p2.text = "AlphaMetricx PR Intelligence Platform"
    p2.font.size = Pt(18)
    p2.font.color.rgb = RGBColor(0x6b, 0x72, 0x80)
    p2.alignment = PP_ALIGN.CENTER

    # Content slides
    sections = re.split(r'\n#{1,3}\s+', content)
    for sec in sections:
        if not sec.strip():
            continue
        lines = sec.strip().split('\n')
        heading = lines[0].strip('#').strip() if lines else "Analysis"
        body = '\n'.join(lines[1:]).strip() if len(lines) > 1 else ""

        csl = prs.slides.add_slide(prs.slide_layouts[6])
        tb = csl.shapes.add_textbox(Inches(0.8), Inches(0.5), Inches(11.5), Inches(1))
        tft = tb.text_frame
        pt = tft.paragraphs[0]
        pt.text = heading
        pt.font.size = Pt(28)
        pt.font.bold = True
        pt.font.color.rgb = RGBColor(0x0d, 0x94, 0x88)

        if body:
            cb = csl.shapes.add_textbox(Inches(0.8), Inches(1.6), Inches(11.5), Inches(5.4))
            ctf = cb.text_frame
            ctf.word_wrap = True
            for bline in body.split('\n')[:20]:
                cp = ctf.add_paragraph()
                cp.text = bline.strip('- *')
                cp.font.size = Pt(14)
                cp.space_after = Pt(6)

    buf = io.BytesIO()
    prs.save(buf)
    buf.seek(0)
    return buf
PYEOF

# ─── backend/routers/__init__.py ───
cat > "$ROOT/backend/routers/__init__.py" << 'EOF'
EOF

# ─── backend/routers/chat.py ───
cat > "$ROOT/backend/routers/chat.py" << 'PYEOF'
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
PYEOF

# ─── backend/main.py ───
cat > "$ROOT/backend/main.py" << 'PYEOF'
import os
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from dotenv import load_dotenv
from routers.chat import router as chat_router

load_dotenv()

app = FastAPI(title="AlphaMetricx PR Intelligence API", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=[os.getenv("FRONTEND_URL", "http://localhost:5173"), "http://localhost:3000"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(chat_router)

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=int(os.getenv("PORT", 8000)), reload=True)
PYEOF

# ════════════════════════════════════════════════════════
# FRONTEND FILES
# ════════════════════════════════════════════════════════

# ─── package.json ───
cat > "$ROOT/frontend/package.json" << 'JSONEOF'
{
  "name": "alphametricx-pr-intelligence",
  "private": true,
  "version": "1.0.0",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "vite build",
    "preview": "vite preview"
  },
  "dependencies": {
    "react": "^18.3.1",
    "react-dom": "^18.3.1",
    "react-markdown": "^9.0.1",
    "remark-gfm": "^4.0.0",
    "zustand": "^4.5.5"
  },
  "devDependencies": {
    "@types/react": "^18.3.8",
    "@vitejs/plugin-react": "^4.3.1",
    "vite": "^5.4.7"
  }
}
JSONEOF

# ─── vite.config.js ───
cat > "$ROOT/frontend/vite.config.js" << 'JSEOF'
import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';
export default defineConfig({
  plugins: [react()],
  server: { port: 5173, proxy: { '/api': 'http://localhost:8000' } },
  build: { sourcemap: false, minify: 'terser' }
});
JSEOF

# ─── index.html ───
cat > "$ROOT/frontend/index.html" << 'HTMLEOF'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width,initial-scale=1.0"/>
<title>AlphaMetricx PR Intelligence</title>
<link rel="icon" type="image/svg+xml" href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 32 32'><rect width='32' height='32' rx='8' fill='%230d9488'/><text x='50%25' y='55%25' font-size='18' fill='white' text-anchor='middle' dominant-baseline='middle' font-weight='bold'>PR</text></svg>"/>
</head>
<body><div id="root"></div><script type="module" src="/src/main.jsx"></script></body>
</html>
HTMLEOF

# ─── src/main.jsx ───
cat > "$ROOT/frontend/src/main.jsx" << 'JSXEOF'
import React from 'react';
import ReactDOM from 'react-dom/client';
import App from './App.jsx';
import './index.css';
ReactDOM.createRoot(document.getElementById('root')).render(<React.StrictMode><App/></React.StrictMode>);
JSXEOF

# ─── src/index.css ───
cat > "$ROOT/frontend/src/index.css" << 'CSSEOF'
*,*::before,*::after{box-sizing:border-box;margin:0;padding:0}
:root{
--primary:#0d9488;--primary-dark:#0f766e;--primary-light:#99f6e4;--primary-bg:#f0fdfa;
--bg:#ffffff;--bg-alt:#f8fafa;--sidebar-bg:#f7fafa;
--text:#1a2e35;--text-secondary:#5f7a84;--text-light:#94a3b8;
--border:#e2eded;--border-light:#f0f5f5;
--radius:12px;--radius-sm:8px;--radius-xs:6px;
--shadow:0 1px 3px rgba(0,0,0,0.06);--shadow-md:0 4px 12px rgba(0,0,0,0.08);
--transition:all 0.2s ease;
--font:-apple-system,BlinkMacSystemFont,'Segoe UI','Inter',sans-serif;
}
html,body,#root{height:100%;font-family:var(--font);color:var(--text);background:var(--bg)}
::-webkit-scrollbar{width:6px}::-webkit-scrollbar-track{background:transparent}::-webkit-scrollbar-thumb{background:var(--border);border-radius:3px}
button{cursor:pointer;font-family:inherit}
.app{display:flex;height:100vh;overflow:hidden}
.sidebar{width:270px;background:var(--sidebar-bg);border-right:1px solid var(--border);display:flex;flex-direction:column;overflow-y:auto;flex-shrink:0}
.sidebar-section{padding:16px 20px}
.sidebar-title{font-size:11px;font-weight:700;text-transform:uppercase;letter-spacing:1.2px;color:var(--text-light);margin-bottom:12px}
.skill-item{display:flex;align-items:center;gap:10px;padding:9px 14px;border-radius:var(--radius-xs);cursor:pointer;font-size:13.5px;color:var(--text-secondary);transition:var(--transition);border:none;background:none;width:100%;text-align:left}
.skill-item:hover{background:var(--primary-bg);color:var(--primary-dark)}
.skill-item.active{background:var(--primary-bg);color:var(--primary);font-weight:600}
.skill-dot{width:7px;height:7px;border-radius:50%;background:var(--border);flex-shrink:0}
.skill-item.active .skill-dot{background:var(--primary)}
.source-toggle{display:flex;align-items:center;justify-content:space-between;padding:8px 0}
.source-info{display:flex;flex-direction:column}
.source-name{font-size:13.5px;font-weight:600;color:var(--text)}
.source-desc{font-size:11px;color:var(--text-light)}
.toggle{width:44px;height:24px;border-radius:12px;border:none;padding:2px;cursor:pointer;transition:var(--transition)}
.toggle.on{background:var(--primary)}.toggle.off{background:var(--border)}
.toggle-knob{width:20px;height:20px;border-radius:50%;background:white;transition:var(--transition);box-shadow:var(--shadow)}
.toggle.on .toggle-knob{transform:translateX(20px)}
.main{flex:1;display:flex;flex-direction:column;overflow:hidden}
.header{height:56px;display:flex;align-items:center;justify-content:space-between;padding:0 24px;border-bottom:1px solid var(--border);background:var(--bg);flex-shrink:0}
.header-left{display:flex;align-items:center;gap:12px}
.logo-badge{width:36px;height:36px;border-radius:var(--radius-sm);background:var(--primary);display:flex;align-items:center;justify-content:center;color:white;font-weight:700;font-size:13px}
.header-title{font-size:16px;font-weight:700;color:var(--text)}.header-sub{font-size:12px;color:var(--primary);font-weight:500}
.header-right{display:flex;align-items:center;gap:14px}
.status-badge{display:flex;align-items:center;gap:6px;font-size:12px;font-weight:600;color:var(--primary);background:var(--primary-bg);padding:6px 14px;border-radius:20px}
.status-dot{width:7px;height:7px;border-radius:50%;background:var(--primary);animation:pulse 2s infinite}
@keyframes pulse{0%,100%{opacity:1}50%{opacity:0.4}}
.provider-select{padding:6px 12px;border:1px solid var(--border);border-radius:var(--radius-xs);font-size:12.5px;color:var(--text);background:var(--bg);font-weight:500}
.new-chat-btn{display:flex;align-items:center;gap:6px;padding:7px 16px;border:1px solid var(--border);border-radius:var(--radius-xs);background:var(--bg);font-size:12.5px;color:var(--text);font-weight:500;transition:var(--transition)}
.new-chat-btn:hover{border-color:var(--primary);color:var(--primary)}
.chat-area{flex:1;overflow-y:auto;padding:20px 24px}
.welcome{display:flex;flex-direction:column;align-items:center;justify-content:center;height:100%;text-align:center;padding:40px}
.welcome-badge{width:64px;height:64px;border-radius:50%;background:var(--primary);display:flex;align-items:center;justify-content:center;color:white;font-weight:700;font-size:22px;margin-bottom:20px}
.welcome h2{font-size:24px;font-weight:700;color:var(--text);margin-bottom:8px}
.welcome p{color:var(--text-secondary);font-size:14px;max-width:500px;line-height:1.6;margin-bottom:28px}
.quick-prompts{display:flex;flex-wrap:wrap;gap:10px;justify-content:center;max-width:700px}
.quick-prompt{padding:10px 18px;border:1px solid var(--border);border-radius:20px;font-size:13px;color:var(--text-secondary);background:var(--bg);transition:var(--transition)}
.quick-prompt:hover{border-color:var(--primary);color:var(--primary);background:var(--primary-bg)}
.message{margin-bottom:20px;animation:fadeIn 0.3s ease}
@keyframes fadeIn{from{opacity:0;transform:translateY(8px)}to{opacity:1;transform:none}}
.msg-user{display:flex;justify-content:flex-end}
.msg-user .msg-bubble{background:var(--primary);color:white;border-radius:var(--radius) var(--radius) 4px var(--radius);max-width:70%;padding:12px 18px;font-size:14px;line-height:1.6}
.msg-ai{display:flex;gap:12px;align-items:flex-start}
.msg-avatar{width:32px;height:32px;border-radius:var(--radius-sm);background:var(--primary-bg);display:flex;align-items:center;justify-content:center;font-size:14px;flex-shrink:0;color:var(--primary);font-weight:700}
.msg-ai .msg-content{flex:1;min-width:0}
.msg-ai .msg-bubble{background:var(--bg-alt);border:1px solid var(--border-light);border-radius:4px var(--radius) var(--radius) var(--radius);padding:16px 20px;font-size:14px;line-height:1.7;max-width:100%}
.msg-bubble h1,.msg-bubble h2,.msg-bubble h3{color:var(--primary-dark);margin:16px 0 8px;font-size:16px}
.msg-bubble h1{font-size:18px}.msg-bubble h3{font-size:14px}
.msg-bubble table{width:100%;border-collapse:collapse;margin:12px 0;font-size:13px}
.msg-bubble th{background:var(--primary);color:white;padding:8px 12px;text-align:left;font-weight:600}
.msg-bubble td{padding:8px 12px;border-bottom:1px solid var(--border)}
.msg-bubble tr:nth-child(even){background:var(--primary-bg)}
.msg-bubble ul,.msg-bubble ol{padding-left:20px;margin:8px 0}
.msg-bubble li{margin:4px 0}
.msg-bubble strong{color:var(--primary-dark)}
.msg-bubble code{background:var(--primary-bg);padding:2px 6px;border-radius:4px;font-size:12.5px}
.msg-bubble blockquote{border-left:3px solid var(--primary);padding:8px 16px;margin:12px 0;background:var(--primary-bg);border-radius:0 var(--radius-xs) var(--radius-xs) 0}
.msg-actions{display:flex;gap:8px;margin-top:10px}
.msg-action-btn{padding:5px 12px;border:1px solid var(--border);border-radius:var(--radius-xs);font-size:11.5px;color:var(--text-secondary);background:var(--bg);transition:var(--transition);display:flex;align-items:center;gap:5px}
.msg-action-btn:hover{border-color:var(--primary);color:var(--primary)}
.typing-indicator{display:flex;align-items:center;gap:4px;padding:4px 0}
.typing-dot{width:6px;height:6px;border-radius:50%;background:var(--primary);animation:typing 1.4s infinite}
.typing-dot:nth-child(2){animation-delay:0.2s}.typing-dot:nth-child(3){animation-delay:0.4s}
@keyframes typing{0%,60%,100%{transform:translateY(0);opacity:0.4}30%{transform:translateY(-8px);opacity:1}}
.input-area{padding:16px 24px;border-top:1px solid var(--border);background:var(--bg)}
.format-pills{display:flex;gap:8px;margin-bottom:12px;flex-wrap:wrap}
.format-pill{padding:6px 16px;border:1px solid var(--border);border-radius:20px;font-size:12.5px;color:var(--text-secondary);background:var(--bg);transition:var(--transition);font-weight:500}
.format-pill:hover{border-color:var(--primary);color:var(--primary)}
.format-pill.active{background:var(--primary);color:white;border-color:var(--primary)}
.input-row{display:flex;gap:10px;align-items:flex-end}
.input-wrapper{flex:1;position:relative}
.input-wrapper textarea{width:100%;padding:14px 18px;border:1px solid var(--border);border-radius:var(--radius);font-size:14px;font-family:inherit;resize:none;min-height:48px;max-height:160px;line-height:1.5;transition:var(--transition);background:var(--bg-alt)}
.input-wrapper textarea:focus{outline:none;border-color:var(--primary);box-shadow:0 0 0 3px rgba(13,148,136,0.1)}
.input-wrapper textarea::placeholder{color:var(--text-light)}
.voice-btn{width:44px;height:44px;border-radius:50%;border:1px solid var(--border);background:var(--bg);display:flex;align-items:center;justify-content:center;transition:var(--transition);flex-shrink:0}
.voice-btn:hover{border-color:var(--primary);color:var(--primary)}
.voice-btn.recording{background:#ef4444;border-color:#ef4444;color:white;animation:pulse-record 1.5s infinite}
@keyframes pulse-record{0%,100%{box-shadow:0 0 0 0 rgba(239,68,68,0.4)}50%{box-shadow:0 0 0 10px rgba(239,68,68,0)}}
.send-btn{width:44px;height:44px;border-radius:50%;border:none;background:var(--primary);color:white;display:flex;align-items:center;justify-content:center;transition:var(--transition);flex-shrink:0}
.send-btn:hover{background:var(--primary-dark);transform:scale(1.05)}
.send-btn:disabled{opacity:0.4;transform:none}
.settings-btn{width:36px;height:36px;border-radius:50%;border:1px solid var(--border);background:var(--bg);display:flex;align-items:center;justify-content:center;color:var(--text-light);transition:var(--transition);flex-shrink:0}
.settings-btn:hover{color:var(--primary);border-color:var(--primary)}
@media(max-width:768px){.sidebar{display:none}.app{flex-direction:column}}
CSSEOF

# ─── src/store/appStore.js ───
cat > "$ROOT/frontend/src/store/appStore.js" << 'JSEOF'
import { create } from 'zustand';

const useStore = create((set, get) => ({
  skill: 'pr_monitoring',
  setSkill: (s) => set({ skill: s }),
  sources: { alphametricx: true, web: false, social: false },
  toggleSource: (s) => set((st) => ({ sources: { ...st.sources, [s]: !st.sources[s] } })),
  format: 'chat',
  setFormat: (f) => set({ format: f }),
  provider: 'anthropic',
  setProvider: (p) => set({ provider: p }),
  conversations: {},
  activeConv: null,
  messages: [],
  isStreaming: false,
  newChat: () => {
    const id = Date.now().toString(36);
    set((st) => ({ activeConv: id, messages: [], conversations: { ...st.conversations, [id]: [] } }));
  },
  addMessage: (msg) => set((st) => ({ messages: [...st.messages, msg] })),
  updateLastAI: (token) => set((st) => {
    const msgs = [...st.messages];
    const last = msgs[msgs.length - 1];
    if (last && last.role === 'assistant') { last.content += token; }
    return { messages: msgs };
  }),
  setStreaming: (v) => set({ isStreaming: v }),
}));

export default useStore;
JSEOF

# ─── src/utils/apiService.js ───
cat > "$ROOT/frontend/src/utils/apiService.js" << 'JSEOF'
const BASE = '/api';

export async function streamChat(payload, onToken, onDone) {
  const res = await fetch(`${BASE}/chat`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload),
  });
  const reader = res.body.getReader();
  const dec = new TextDecoder();
  let buf = '';
  while (true) {
    const { done, value } = await reader.read();
    if (done) break;
    buf += dec.decode(value, { stream: true });
    const lines = buf.split('\n');
    buf = lines.pop();
    for (const line of lines) {
      if (line.startsWith('data: ')) {
        const d = line.slice(6).trim();
        if (d === '[DONE]') { onDone(); return; }
        try { const j = JSON.parse(d); if (j.token) onToken(j.token); } catch {}
      }
    }
  }
  onDone();
}

export async function exportContent(content, format, title) {
  const res = await fetch(`${BASE}/export`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ content, format, title }),
  });
  const blob = await res.blob();
  const ext = format === 'pptx' ? 'pptx' : 'html';
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url; a.download = `${title}.${ext}`; a.click();
  URL.revokeObjectURL(url);
}
JSEOF

# ─── src/App.jsx ───
cat > "$ROOT/frontend/src/App.jsx" << 'JSXEOF'
import React from 'react';
import Sidebar from './components/layout/Sidebar.jsx';
import AppHeader from './components/layout/AppHeader.jsx';
import ChatWindow from './components/chat/ChatWindow.jsx';
import MessageInput from './components/chat/MessageInput.jsx';

export default function App() {
  return (
    <div className="app">
      <Sidebar />
      <div className="main">
        <AppHeader />
        <ChatWindow />
        <MessageInput />
      </div>
    </div>
  );
}
JSXEOF

# ─── Sidebar.jsx ───
cat > "$ROOT/frontend/src/components/layout/Sidebar.jsx" << 'JSXEOF'
import React from 'react';
import useStore from '../../store/appStore.js';

const SKILLS = [
  { id: 'pr_monitoring', label: 'PR Monitoring' },
  { id: 'consumer_research', label: 'Consumer Research' },
  { id: 'secondary_research', label: 'Secondary Research' },
  { id: 'media_relations', label: 'Media Relations' },
  { id: 'crisis_communications', label: 'Crisis Communications' },
  { id: 'csr_community', label: 'CSR & Community' },
  { id: 'digital_pr', label: 'Digital PR & Content' },
  { id: 'brand_reputation', label: 'Brand Reputation' },
  { id: 'thought_leadership', label: 'Thought Leadership' },
  { id: 'competitive_intelligence', label: 'Competitive Intelligence' },
  { id: 'stakeholder_analysis', label: 'Stakeholder Analysis' },
];

const SOURCES = [
  { id: 'alphametricx', name: 'AlphaMetricx', desc: 'News · Blogs · Forums · Print' },
  { id: 'web', name: 'Web Search', desc: 'Real-time search' },
  { id: 'social', name: 'Social Media', desc: 'X · Reddit · LinkedIn' },
];

export default function Sidebar() {
  const { skill, setSkill, sources, toggleSource } = useStore();
  return (
    <div className="sidebar">
      <div className="sidebar-section">
        <div className="sidebar-title">PR Skills</div>
        {SKILLS.map((s) => (
          <button key={s.id} className={`skill-item ${skill === s.id ? 'active' : ''}`} onClick={() => setSkill(s.id)}>
            <span className="skill-dot" />
            {s.label}
          </button>
        ))}
      </div>
      <div className="sidebar-section" style={{ borderTop: '1px solid var(--border)' }}>
        <div className="sidebar-title">Data Sources</div>
        {SOURCES.map((s) => (
          <div key={s.id} className="source-toggle">
            <div className="source-info"><span className="source-name">{s.name}</span><span className="source-desc">{s.desc}</span></div>
            <button className={`toggle ${sources[s.id] ? 'on' : 'off'}`} onClick={() => toggleSource(s.id)}>
              <div className="toggle-knob" />
            </button>
          </div>
        ))}
      </div>
    </div>
  );
}
JSXEOF

# ─── AppHeader.jsx ───
cat > "$ROOT/frontend/src/components/layout/AppHeader.jsx" << 'JSXEOF'
import React from 'react';
import useStore from '../../store/appStore.js';

export default function AppHeader() {
  const { provider, setProvider, newChat } = useStore();
  return (
    <div className="header">
      <div className="header-left">
        <div className="logo-badge">PR</div>
        <div><div className="header-title">AlphaMetricx</div><div className="header-sub">PR Intelligence</div></div>
      </div>
      <div className="header-right">
        <div className="status-badge"><span className="status-dot" />Live · AI Powered</div>
        <select className="provider-select" value={provider} onChange={(e) => setProvider(e.target.value)}>
          <option value="anthropic">Claude Sonnet</option>
          <option value="openai">GPT-4o</option>
        </select>
        <button className="new-chat-btn" onClick={newChat}>↻ New Chat</button>
      </div>
    </div>
  );
}
JSXEOF

# ─── ChatWindow.jsx ───
cat > "$ROOT/frontend/src/components/chat/ChatWindow.jsx" << 'JSXEOF'
import React, { useRef, useEffect } from 'react';
import useStore from '../../store/appStore.js';
import MessageBubble from './MessageBubble.jsx';
import WelcomeScreen from './WelcomeScreen.jsx';

export default function ChatWindow() {
  const { messages, isStreaming } = useStore();
  const endRef = useRef(null);
  useEffect(() => { endRef.current?.scrollIntoView({ behavior: 'smooth' }); }, [messages]);

  return (
    <div className="chat-area">
      {messages.length === 0 ? <WelcomeScreen /> : (
        <>
          {messages.map((m, i) => <MessageBubble key={i} message={m} isLast={i === messages.length - 1} />)}
          {isStreaming && messages[messages.length - 1]?.role !== 'assistant' && (
            <div className="message msg-ai">
              <div className="msg-avatar">AI</div>
              <div className="msg-content"><div className="msg-bubble"><div className="typing-indicator"><span className="typing-dot"/><span className="typing-dot"/><span className="typing-dot"/></div></div></div>
            </div>
          )}
        </>
      )}
      <div ref={endRef} />
    </div>
  );
}
JSXEOF

# ─── MessageBubble.jsx ───
cat > "$ROOT/frontend/src/components/chat/MessageBubble.jsx" << 'JSXEOF'
import React from 'react';
import ReactMarkdown from 'react-markdown';
import remarkGfm from 'remark-gfm';
import { exportContent } from '../../utils/apiService.js';

export default function MessageBubble({ message }) {
  if (message.role === 'user') {
    return <div className="message msg-user"><div className="msg-bubble">{message.content}</div></div>;
  }
  const handleExport = (fmt) => exportContent(message.content, fmt, 'PR_Intelligence_Report');
  return (
    <div className="message msg-ai">
      <div className="msg-avatar">AI</div>
      <div className="msg-content">
        <div className="msg-bubble">
          <ReactMarkdown remarkPlugins={[remarkGfm]}>{message.content}</ReactMarkdown>
        </div>
        {message.content && (
          <div className="msg-actions">
            <button className="msg-action-btn" onClick={() => handleExport('html')}>⬇ HTML</button>
            <button className="msg-action-btn" onClick={() => handleExport('pptx')}>⬇ PPTX</button>
            <button className="msg-action-btn" onClick={() => handleExport('pdf')}>⬇ PDF</button>
            <button className="msg-action-btn" onClick={() => navigator.clipboard.writeText(message.content)}>📋 Copy</button>
          </div>
        )}
      </div>
    </div>
  );
}
JSXEOF

# ─── WelcomeScreen.jsx ───
cat > "$ROOT/frontend/src/components/chat/WelcomeScreen.jsx" << 'JSXEOF'
import React from 'react';
import useStore from '../../store/appStore.js';

const PROMPTS = [
  'Media monitoring report',
  'Brand sentiment analysis',
  'Crisis comms plan',
  'Press release draft',
  'Share of voice analysis',
  'Stakeholder mapping',
  'Competitor PR audit',
  'Thought leadership strategy',
];

export default function WelcomeScreen() {
  const { addMessage } = useStore();
  const handleClick = (p) => {
    addMessage({ role: 'user', content: p });
    // trigger send via custom event
    window.dispatchEvent(new CustomEvent('quickPrompt', { detail: p }));
  };
  return (
    <div className="welcome">
      <div className="welcome-badge">PR</div>
      <h2>PR Intelligence Platform</h2>
      <p>AI-powered PR monitoring, research, and strategy — built on AlphaMetricx data. Ask anything about your brand, competitors, or media landscape.</p>
      <div className="quick-prompts">
        {PROMPTS.map((p) => <button key={p} className="quick-prompt" onClick={() => handleClick(p)}>{p}</button>)}
      </div>
    </div>
  );
}
JSXEOF

# ─── MessageInput.jsx ───
cat > "$ROOT/frontend/src/components/chat/MessageInput.jsx" << 'JSXEOF'
import React, { useState, useRef, useEffect, useCallback } from 'react';
import useStore from '../../store/appStore.js';
import { streamChat } from '../../utils/apiService.js';

const FORMATS = [
  { id: 'chat', label: 'Chat' },
  { id: 'html_report', label: 'HTML Report' },
  { id: 'table_chart', label: 'Table / Chart' },
  { id: 'executive_summary', label: 'Executive Summary' },
  { id: 'press_release', label: 'Press Release' },
  { id: 'pdf_ready', label: 'PDF Ready' },
];

export default function MessageInput() {
  const [text, setText] = useState('');
  const [recording, setRecording] = useState(false);
  const recognitionRef = useRef(null);
  const textareaRef = useRef(null);
  const { format, setFormat, skill, sources, isStreaming, setStreaming, addMessage, updateLastAI, messages } = useStore();

  const send = useCallback(async (msg) => {
    const m = msg || text.trim();
    if (!m || isStreaming) return;
    if (!msg) setText('');
    const activeSources = Object.entries(sources).filter(([,v]) => v).map(([k]) => k);
    const history = messages.map((x) => ({ role: x.role, content: x.content }));
    addMessage({ role: 'user', content: m });
    addMessage({ role: 'assistant', content: '' });
    setStreaming(true);
    try {
      await streamChat(
        { message: m, skill, sources: activeSources, output_format: format, history },
        (token) => updateLastAI(token),
        () => setStreaming(false)
      );
    } catch (e) {
      updateLastAI('\n\n⚠️ Error connecting to API. Check your backend and API keys.');
      setStreaming(false);
    }
  }, [text, isStreaming, format, skill, sources, messages]);

  useEffect(() => {
    const handler = (e) => send(e.detail);
    window.addEventListener('quickPrompt', handler);
    return () => window.removeEventListener('quickPrompt', handler);
  }, [send]);

  const handleKey = (e) => { if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); send(); } };

  const toggleVoice = () => {
    if (!('webkitSpeechRecognition' in window || 'SpeechRecognition' in window)) {
      alert('Speech recognition not supported'); return;
    }
    if (recording) { recognitionRef.current?.stop(); setRecording(false); return; }
    const SR = window.SpeechRecognition || window.webkitSpeechRecognition;
    const r = new SR();
    r.continuous = false; r.interimResults = false; r.lang = 'en-US';
    r.onresult = (e) => { setText((p) => p + e.results[0][0].transcript); setRecording(false); };
    r.onerror = () => setRecording(false);
    r.onend = () => setRecording(false);
    recognitionRef.current = r;
    r.start();
    setRecording(true);
  };

  useEffect(() => {
    if (textareaRef.current) {
      textareaRef.current.style.height = 'auto';
      textareaRef.current.style.height = Math.min(textareaRef.current.scrollHeight, 160) + 'px';
    }
  }, [text]);

  return (
    <div className="input-area">
      <div className="format-pills">
        {FORMATS.map((f) => (
          <button key={f.id} className={`format-pill ${format === f.id ? 'active' : ''}`} onClick={() => setFormat(f.id)}>{f.label}</button>
        ))}
      </div>
      <div className="input-row">
        <div className="input-wrapper">
          <textarea ref={textareaRef} value={text} onChange={(e) => setText(e.target.value)} onKeyDown={handleKey}
            placeholder="Ask about PR Monitoring...  (Shift+Enter for new line)" rows={1} disabled={isStreaming} />
        </div>
        <button className={`voice-btn ${recording ? 'recording' : ''}`} onClick={toggleVoice} title="Voice input">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><path d="M12 1a3 3 0 0 0-3 3v8a3 3 0 0 0 6 0V4a3 3 0 0 0-3-3z"/><path d="M19 10v2a7 7 0 0 1-14 0v-2"/><line x1="12" y1="19" x2="12" y2="23"/><line x1="8" y1="23" x2="16" y2="23"/></svg>
        </button>
        <button className="send-btn" onClick={() => send()} disabled={isStreaming || !text.trim()} title="Send">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="currentColor"><path d="M2.01 21L23 12 2.01 3 2 10l15 2-15 2z"/></svg>
        </button>
        <button className="settings-btn" title="Settings">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83-2.83l.06-.06A1.65 1.65 0 0 0 4.68 15a1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 2.83-2.83l.06.06A1.65 1.65 0 0 0 9 4.68a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 2.83l-.06.06A1.65 1.65 0 0 0 19.4 9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"/></svg>
        </button>
      </div>
    </div>
  );
}
JSXEOF

# ════════════════════════════════════════════════════════
# START SCRIPT
# ════════════════════════════════════════════════════════

cat > "$ROOT/start.sh" << 'STARTEOF'
#!/usr/bin/env bash
set -e
ROOT="$(cd "$(dirname "$0")" && pwd)"

echo ""
echo "╔══════════════════════════════════════════════════╗"
echo "║    Starting AlphaMetricx PR Intelligence         ║"
echo "╚══════════════════════════════════════════════════╝"
echo ""

# Check Python
if ! command -v python3 &>/dev/null; then echo "❌ Python3 required"; exit 1; fi
if ! command -v node &>/dev/null; then echo "❌ Node.js required"; exit 1; fi

# Backend setup
echo "🐍 Setting up backend..."
cd "$ROOT/backend"
if [ ! -d "venv" ]; then
  python3 -m venv venv
fi
source venv/bin/activate
pip install -q -r requirements.txt 2>/dev/null

echo "🔑 Checking API keys..."
if grep -q "your-anthropic-key-here" .env 2>/dev/null; then
  echo ""
  echo "⚠️  Please set your API key in backend/.env"
  echo "   Edit: $ROOT/backend/.env"
  echo "   Set: ANTHROPIC_API_KEY=sk-ant-..."
  echo ""
fi

echo "🚀 Starting backend on port 8000..."
cd "$ROOT/backend"
python3 main.py &
BACKEND_PID=$!

# Frontend setup
echo "🎨 Setting up frontend..."
cd "$ROOT/frontend"
if [ ! -d "node_modules" ]; then
  npm install --silent 2>/dev/null
fi

echo "🚀 Starting frontend on port 5173..."
npm run dev &
FRONTEND_PID=$!

echo ""
echo "╔══════════════════════════════════════════════════╗"
echo "║  ✅ AlphaMetricx PR Intelligence is LIVE!        ║"
echo "║                                                  ║"
echo "║  🌐 Frontend:  http://localhost:5173             ║"
echo "║  🔌 Backend:   http://localhost:8000             ║"
echo "║  📊 Health:    http://localhost:8000/api/health  ║"
echo "║                                                  ║"
echo "║  Press Ctrl+C to stop all services               ║"
echo "╚══════════════════════════════════════════════════╝"
echo ""

cleanup() { kill $BACKEND_PID $FRONTEND_PID 2>/dev/null; exit 0; }
trap cleanup SIGINT SIGTERM
wait
STARTEOF

chmod +x "$ROOT/start.sh"

echo ""
echo "╔══════════════════════════════════════════════════╗"
echo "║  ✅ Project created successfully!                ║"
echo "║                                                  ║"
echo "║  Next steps:                                     ║"
echo "║  1. Edit backend/.env with your API key          ║"
echo "║  2. Run: bash start.sh                           ║"
echo "║                                                  ║"
echo "╚══════════════════════════════════════════════════╝"