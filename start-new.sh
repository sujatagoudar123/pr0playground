#!/usr/bin/env bash
set -e

ROOT="$(cd "$(dirname "$0")" && pwd)"

echo ""
echo "╔══════════════════════════════════════════════════╗"
echo "║    Starting AlphaMetricx PR Intelligence         ║"
echo "╚══════════════════════════════════════════════════╝"
echo ""

# ─────────────────────────────────────────────
# Check Python
# ─────────────────────────────────────────────
if ! command -v python &>/dev/null && ! command -v python3 &>/dev/null && ! command -v py &>/dev/null; then
  echo "❌ Python is not installed or not in PATH"
  exit 1
fi

echo "✅ Python detected"

# ─────────────────────────────────────────────
# Check Node.js
# ─────────────────────────────────────────────
if ! command -v node &>/dev/null; then
  echo "❌ Node.js is required"
  exit 1
fi

echo "✅ Node.js detected"

# ─────────────────────────────────────────────
# Backend Setup
# ─────────────────────────────────────────────
echo ""
echo "🐍 Setting up backend..."
cd "$ROOT/backend"

# Create venv if not exists
if [ ! -d "venv" ]; then
  echo "📦 Creating virtual environment..."
  python -m venv venv || python3 -m venv venv || py -3.12 -m venv venv
fi

# Activate venv
if [ -f "venv/Scripts/activate" ]; then
  echo "🔧 Activating venv (Windows)..."
  source venv/Scripts/activate
elif [ -f "venv/bin/activate" ]; then
  echo "🔧 Activating venv (Linux/Mac)..."
  source venv/bin/activate
else
  echo "❌ Could not find virtual environment"
  exit 1
fi

# Upgrade pip (inside venv)
echo "⬆️  Upgrading pip..."
python -m pip install --upgrade pip >/dev/null 2>&1

# Install dependencies
echo "📦 Installing backend dependencies..."
pip install -r requirements.txt

# Check API key
if grep -q "your-anthropic-key-here" .env 2>/dev/null; then
  echo ""
  echo "⚠️  WARNING: API key not set!"
  echo "👉 Edit: backend/.env"
  echo "👉 Set: ANTHROPIC_API_KEY=your-key"
  echo ""
fi

# Start backend (FORCE venv python)
echo "🚀 Starting backend on port 8000..."

if [ -f "venv/Scripts/python.exe" ]; then
  ./venv/Scripts/python.exe main.py &
else
  python main.py &
fi

BACKEND_PID=$!

# Wait a bit to ensure backend starts
sleep 2

# ─────────────────────────────────────────────
# Frontend Setup
# ─────────────────────────────────────────────
echo ""
echo "🎨 Setting up frontend..."
cd "$ROOT/frontend"

if [ ! -d "node_modules" ]; then
  echo "📦 Installing frontend dependencies..."
  npm install
fi

echo "🚀 Starting frontend on port 5173..."
npm run dev &
FRONTEND_PID=$!

# ─────────────────────────────────────────────
# Success Message
# ─────────────────────────────────────────────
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

# ─────────────────────────────────────────────
# Cleanup on exit
# ─────────────────────────────────────────────
cleanup() {
  echo ""
  echo "🛑 Stopping services..."
  kill $BACKEND_PID $FRONTEND_PID 2>/dev/null
  exit 0
}

trap cleanup SIGINT SIGTERM
wait