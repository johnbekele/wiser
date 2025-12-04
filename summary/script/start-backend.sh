#!/bin/bash

# Start Wise Trade Backend locally

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="${SCRIPT_DIR}/wise-Trade"

cd "$BACKEND_DIR"

# Check if virtual environment exists
if [ ! -d "myenv" ]; then
    echo "❌ Virtual environment not found. Please run setup-local-backend.sh first"
    exit 1
fi

# Activate virtual environment
source myenv/bin/activate

# Check if .env file exists
if [ ! -f ".env" ]; then
    echo "⚠️  Warning: .env file not found!"
    echo "Please create a .env file with required environment variables."
    echo "See RUN_LOCALLY.md for details."
    echo ""
fi

echo "🚀 Starting Wise Trade Backend..."
echo "📍 Backend API: http://localhost:8000"
echo "📚 API Docs: http://localhost:8000/docs"
echo ""
echo "Press Ctrl+C to stop the server"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Start uvicorn
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload

