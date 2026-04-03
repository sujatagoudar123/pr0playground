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
