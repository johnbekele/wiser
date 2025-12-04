#!/bin/bash

# Docker Compose Setup Script
# This script sets up environment variables and fixes common Docker Compose issues

set -e  # Exit on error

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="${SCRIPT_DIR}/.env"

echo "Setting up Docker Compose environment..."

# Check if .env file exists
if [ -f "$ENV_FILE" ]; then
    echo "Warning: .env file already exists at $ENV_FILE"
    read -p "Do you want to overwrite it? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Keeping existing .env file. Exiting."
        exit 0
    fi
fi

# Create .env file with all required variables
echo "Creating .env file with required environment variables..."
cat > "$ENV_FILE" << 'EOF'
# Frontend Configuration
FRONTEND_URL=http://localhost:3000
API_URL=http://localhost:8000

# Backend Configuration
SECRET_KEY=your-secret-key-change-this-in-production
REFRESH_SECRET_KEY=your-refresh-secret-key-change-this-in-production

# Database Configuration
MONGO_URI=mongodb://localhost:27017/wise

# Google AI Configuration
GOOGLE_AI_API=your-google-ai-api-key
GOOGLE_API_KEY=your-google-api-key

# External API Keys
NEWS_API_KEY=your-news-api-key
RAPIDAPI_KEY=your-rapidapi-key
X_API=your-x-api-key

# SMTP Configuration
SMTP_USER=your-smtp-email@gmail.com
SMTP_PASSWORD=your-smtp-password

# IoT Configuration
IOT_SECRET=your-iot-secret-key
EOF

echo ".env file created at $ENV_FILE"
echo ""
echo "IMPORTANT: Please edit .env file and set all the required values:"
echo "  - MONGO_URI: Your MongoDB connection string"
echo "  - SECRET_KEY: A secure random string for JWT tokens"
echo "  - REFRESH_SECRET_KEY: A secure random string for refresh tokens"
echo "  - API keys for external services (if needed)"
echo ""

# Fix frontend Dockerfile to handle volume mounts properly
echo "Checking frontend Dockerfile..."
FRONTEND_DOCKERFILE="${SCRIPT_DIR}/wise-Trade-Client/Dockerfile"

if [ -f "$FRONTEND_DOCKERFILE" ]; then
    # Check if Dockerfile already has the fix
    if ! grep -q "node_modules" "$FRONTEND_DOCKERFILE"; then
        echo "Updating frontend Dockerfile to handle volume mounts..."
        
        # Create a backup
        cp "$FRONTEND_DOCKERFILE" "${FRONTEND_DOCKERFILE}.backup"
        
        # Update Dockerfile - keep it simple, named volume will handle node_modules
        cat > "$FRONTEND_DOCKERFILE" << 'DOCKERFILE_EOF'
FROM node:lts

WORKDIR /app

# Copy package files first for better caching
COPY package*.json ./

# Install dependencies (these will be in named volume in production)
RUN npm install

# Copy the rest of the application
COPY . .

EXPOSE 3000

CMD ["npm", "run", "dev"]
DOCKERFILE_EOF
        
        echo "Frontend Dockerfile updated. Backup saved to ${FRONTEND_DOCKERFILE}.backup"
    else
        echo "Frontend Dockerfile already has volume mount handling."
    fi
else
    echo "Warning: Frontend Dockerfile not found at $FRONTEND_DOCKERFILE"
fi

# Update docker-compose.yml to use named volume for node_modules (better solution)
echo "Checking docker-compose.yml for node_modules volume..."
COMPOSE_FILE="${SCRIPT_DIR}/docker-compose.yml"

if [ -f "$COMPOSE_FILE" ]; then
    # Check if named volume is already configured
    if ! grep -q "frontend_node_modules" "$COMPOSE_FILE"; then
        echo "Updating docker-compose.yml to use named volume for node_modules..."
        
        # Create a backup
        cp "$COMPOSE_FILE" "${COMPOSE_FILE}.backup"
        
        # Update docker-compose.yml using Python
        python3 << PYTHON_SCRIPT
import re
import sys

compose_file = "$COMPOSE_FILE"

try:
    with open(compose_file, 'r') as f:
        content = f.read()
    
    # Add named volume to frontend service
    if 'frontend_node_modules:/app/node_modules' not in content:
        # Find the frontend volumes section and add the named volume
        pattern = r'(  frontend:.*?volumes:\s*\n\s*- ./wise-Trade-Client:/app)'
        replacement = r'\1\n      - frontend_node_modules:/app/node_modules'
        content = re.sub(pattern, replacement, content, flags=re.DOTALL)
    
    # Add volumes section at the end if it doesn't exist
    if 'frontend_node_modules:' not in content:
        if '\nvolumes:\n' not in content:
            content = content.rstrip() + '\n\nvolumes:\n  frontend_node_modules:\n'
        elif 'frontend_node_modules:' not in content:
            # Add to existing volumes section
            content = re.sub(r'(volumes:\s*\n)', r'\1  frontend_node_modules:\n', content)
    
    with open(compose_file, 'w') as f:
        f.write(content)
    
    print("docker-compose.yml updated successfully")
except Exception as e:
    print(f"Error: {e}", file=sys.stderr)
    print("Please manually update docker-compose.yml", file=sys.stderr)
    sys.exit(1)
PYTHON_SCRIPT
        
        if [ $? -ne 0 ]; then
            echo "Warning: Failed to automatically update docker-compose.yml"
            echo "Please manually update the frontend service volumes section to:"
            echo "    volumes:"
            echo "      - ./wise-Trade-Client:/app"
            echo "      - frontend_node_modules:/app/node_modules"
            echo ""
            echo "And add at the end of the file:"
            echo "volumes:"
            echo "  frontend_node_modules:"
        fi
        
        if [ -f "${COMPOSE_FILE}.backup" ]; then
            echo "Backup saved to ${COMPOSE_FILE}.backup"
        fi
    else
        echo "docker-compose.yml already has node_modules volume configured."
    fi
else
    echo "Warning: docker-compose.yml not found at $COMPOSE_FILE"
fi

# Generate secure keys if openssl is available
if command -v openssl &> /dev/null; then
    echo ""
    read -p "Do you want to generate secure random keys for SECRET_KEY and REFRESH_SECRET_KEY? (Y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Nn]$ ]]; then
        SECRET_KEY=$(openssl rand -hex 32)
        REFRESH_SECRET_KEY=$(openssl rand -hex 32)
        
        # Update .env file with generated keys
        if [[ "$OSTYPE" == "darwin"* ]]; then
            # macOS
            sed -i '' "s/SECRET_KEY=.*/SECRET_KEY=$SECRET_KEY/" "$ENV_FILE"
            sed -i '' "s/REFRESH_SECRET_KEY=.*/REFRESH_SECRET_KEY=$REFRESH_SECRET_KEY/" "$ENV_FILE"
        else
            # Linux
            sed -i "s/SECRET_KEY=.*/SECRET_KEY=$SECRET_KEY/" "$ENV_FILE"
            sed -i "s/REFRESH_SECRET_KEY=.*/REFRESH_SECRET_KEY=$REFRESH_SECRET_KEY/" "$ENV_FILE"
        fi
        
        echo "Generated secure keys for SECRET_KEY and REFRESH_SECRET_KEY"
    fi
fi

echo ""
echo "Setup completed!"
echo ""
echo "Next steps:"
echo "1. Edit $ENV_FILE and set all required values (especially MONGO_URI)"
echo "2. Rebuild Docker containers: docker-compose build"
echo "3. Start the services: docker-compose up"
echo ""
echo "If you encounter 'vite: not found' error, run:"
echo "  docker-compose exec frontend npm install"
echo ""

