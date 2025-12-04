#!/bin/bash

# Port Conflict Resolution Script
# This script helps identify and resolve port conflicts for Docker Compose

set -e

BACKEND_PORT=8000
FRONTEND_PORT=3000

echo "Checking for port conflicts..."

# Function to check if a port is in use
check_port() {
    local port=$1
    local service=$2
    
    echo ""
    echo "Checking port $port for $service..."
    
    # Check if port is in use
    if command -v lsof &> /dev/null; then
        PID=$(lsof -ti:$port 2>/dev/null)
        if [ -n "$PID" ]; then
            echo "⚠️  Port $port is already in use!"
            echo "   Process ID: $PID"
            echo "   Process details:"
            ps -p $PID -o pid,user,cmd 2>/dev/null || echo "   (Process details unavailable)"
            return 1
        fi
    elif command -v netstat &> /dev/null; then
        if netstat -tuln 2>/dev/null | grep -q ":$port "; then
            echo "⚠️  Port $port is already in use!"
            echo "   Use 'netstat -tulpn | grep :$port' to see details"
            return 1
        fi
    elif command -v ss &> /dev/null; then
        if ss -tuln 2>/dev/null | grep -q ":$port "; then
            echo "⚠️  Port $port is already in use!"
            echo "   Use 'ss -tulpn | grep :$port' to see details"
            return 1
        fi
    else
        echo "⚠️  Cannot check port (lsof, netstat, or ss not available)"
        return 0
    fi
    
    echo "✅ Port $port is available"
    return 0
}

# Check both ports
BACKEND_CONFLICT=0
FRONTEND_CONFLICT=0

check_port $BACKEND_PORT "backend" || BACKEND_CONFLICT=1
check_port $FRONTEND_PORT "frontend" || FRONTEND_CONFLICT=1

# If no conflicts, exit
if [ $BACKEND_CONFLICT -eq 0 ] && [ $FRONTEND_CONFLICT -eq 0 ]; then
    echo ""
    echo "✅ All ports are available!"
    echo "You can run 'docker compose up' now."
    exit 0
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Port Conflict Resolution"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Check for Docker containers using the ports
echo "Checking for Docker containers using these ports..."
if command -v docker &> /dev/null; then
    BACKEND_CONTAINER=$(docker ps --format "{{.ID}}\t{{.Ports}}" | grep ":$BACKEND_PORT" | awk '{print $1}' | head -1)
    FRONTEND_CONTAINER=$(docker ps --format "{{.ID}}\t{{.Ports}}" | grep ":$FRONTEND_PORT" | awk '{print $1}' | head -1)
    
    if [ -n "$BACKEND_CONTAINER" ]; then
        echo "Found Docker container using port $BACKEND_PORT: $BACKEND_CONTAINER"
        echo "Container details:"
        docker ps --filter "id=$BACKEND_CONTAINER" --format "table {{.ID}}\t{{.Names}}\t{{.Status}}\t{{.Ports}}"
        echo ""
        read -p "Do you want to stop this container? (y/N): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            docker stop $BACKEND_CONTAINER
            echo "✅ Container stopped"
            BACKEND_CONFLICT=0
        fi
    fi
    
    if [ -n "$FRONTEND_CONTAINER" ]; then
        echo "Found Docker container using port $FRONTEND_PORT: $FRONTEND_CONTAINER"
        echo "Container details:"
        docker ps --filter "id=$FRONTEND_CONTAINER" --format "table {{.ID}}\t{{.Names}}\t{{.Status}}\t{{.Ports}}"
        echo ""
        read -p "Do you want to stop this container? (y/N): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            docker stop $FRONTEND_CONTAINER
            echo "✅ Container stopped"
            FRONTEND_CONFLICT=0
        fi
    fi
fi

# If still conflicts, offer to kill processes
if [ $BACKEND_CONFLICT -eq 1 ]; then
    echo ""
    echo "Port $BACKEND_PORT is still in use by a non-Docker process."
    if command -v lsof &> /dev/null; then
        PID=$(lsof -ti:$BACKEND_PORT 2>/dev/null)
        if [ -n "$PID" ]; then
            echo "Process ID: $PID"
            ps -p $PID -o pid,user,cmd
            echo ""
            read -p "Do you want to kill this process? (y/N): " -n 1 -r
            echo
            if [[ $REPLY =~ ^[Yy]$ ]]; then
                kill -9 $PID 2>/dev/null && echo "✅ Process killed" || echo "❌ Failed to kill process (may require sudo)"
                BACKEND_CONFLICT=0
            fi
        fi
    fi
fi

if [ $FRONTEND_CONFLICT -eq 1 ]; then
    echo ""
    echo "Port $FRONTEND_PORT is still in use by a non-Docker process."
    if command -v lsof &> /dev/null; then
        PID=$(lsof -ti:$FRONTEND_PORT 2>/dev/null)
        if [ -n "$PID" ]; then
            echo "Process ID: $PID"
            ps -p $PID -o pid,user,cmd
            echo ""
            read -p "Do you want to kill this process? (y/N): " -n 1 -r
            echo
            if [[ $REPLY =~ ^[Yy]$ ]]; then
                kill -9 $PID 2>/dev/null && echo "✅ Process killed" || echo "❌ Failed to kill process (may require sudo)"
                FRONTEND_CONFLICT=0
            fi
        fi
    fi
fi

# Final check
echo ""
if [ $BACKEND_CONFLICT -eq 0 ] && [ $FRONTEND_CONFLICT -eq 0 ]; then
    echo "✅ All port conflicts resolved!"
    echo "You can now run 'docker compose up'"
else
    echo "⚠️  Some ports are still in use."
    echo ""
    echo "Alternative solutions:"
    echo "1. Change the ports in docker-compose.yml"
    echo "2. Stop the conflicting services manually"
    echo "3. Use 'sudo lsof -ti:$BACKEND_PORT | xargs sudo kill -9' (if you have sudo access)"
    echo ""
    echo "To change ports, edit docker-compose.yml and update:"
    if [ $BACKEND_CONFLICT -eq 1 ]; then
        echo "   backend ports: \"8000:8000\" -> \"8001:8000\" (or another available port)"
    fi
    if [ $FRONTEND_CONFLICT -eq 1 ]; then
        echo "   frontend ports: \"3000:3000\" -> \"3001:3000\" (or another available port)"
    fi
fi

