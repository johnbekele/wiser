#!/bin/bash

# Setup script for running Wise Trade Frontend locally

set -e  # Exit on error

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FRONTEND_DIR="${SCRIPT_DIR}/wise-Trade-Client"

echo "🚀 Setting up Wise Trade Frontend for local development..."
echo ""

# Check if directory exists
if [ ! -d "$FRONTEND_DIR" ]; then
    echo "❌ Error: Frontend directory not found at $FRONTEND_DIR"
    exit 1
fi

cd "$FRONTEND_DIR"

# Check if node_modules exists
if [ ! -d "node_modules" ]; then
    echo "📦 Installing Node.js dependencies..."
    npm install
    echo "✅ Dependencies installed"
else
    echo "✅ node_modules already exists"
    echo "📥 Updating dependencies..."
    npm install
fi

# Check if .env file exists
if [ ! -f ".env" ]; then
    echo "📝 Creating .env file..."
    echo "VITE_API_URL=http://localhost:8000" > .env
    echo "✅ Created .env file with VITE_API_URL=http://localhost:8000"
else
    echo "✅ .env file already exists"
fi

echo ""
echo "✅ Frontend setup complete!"
echo ""
echo "To start the frontend server, run:"
echo "  cd $FRONTEND_DIR"
echo "  npm run dev"
echo ""
echo "Or use: ./start-frontend.sh"

