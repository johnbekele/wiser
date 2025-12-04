# Running Wise Trade Application Locally

This guide will help you run the Wise Trade application locally (without Docker).

## Prerequisites

1. **Python 3.10+** installed
2. **Node.js 18+** and npm installed
3. **MongoDB** connection (MongoDB Atlas or local MongoDB instance)
4. **Environment variables** configured in `.env` files

## Setup Steps

### 1. Backend Setup

```bash
# Navigate to backend directory
cd wise-Trade

# Create virtual environment (if not already created)
python3 -m venv myenv

# Activate virtual environment
# On Linux/Mac:
source myenv/bin/activate
# On Windows:
# myenv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Make sure you have a .env file with required variables
# See .env.example or check BACKEND_DOCUMENTATION.md for required variables
```

### 2. Frontend Setup

```bash
# Navigate to frontend directory
cd wise-Trade-Client

# Install dependencies
npm install
```

### 3. Environment Variables

#### Backend (.env file in `wise-Trade/` directory)

Create or update `wise-Trade/.env` with:

```env
# MongoDB Configuration
MONGO_URI=your_mongodb_connection_string
MONGO_DATABASE=your_database_name

# JWT Configuration
SECRET_KEY=your-secret-key-here
REFRESH_SECRET_KEY=your-refresh-secret-key-here
ALGORITHM=HS256

# SMTP Configuration (for email)
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your-email@gmail.com
SMTP_PASSWORD=your-app-password

# Frontend URL
FRONTEND_URL=http://localhost:3000

# Optional: API Keys
NEWS_API_KEY=your-news-api-key
RAPIDAPI_KEY=your-rapidapi-key
GOOGLE_API_KEY=your-google-api-key
```

#### Frontend (.env file in `wise-Trade-Client/` directory)

Create or update `wise-Trade-Client/.env` with:

```env
VITE_API_URL=http://localhost:8000
```

## Running the Application

### Step 1: Initial Setup (One-time)

#### Setup Backend:
```bash
cd /home/johanan/web-applications/wise-trade-application
./setup-local-backend.sh
```

#### Setup Frontend:
```bash
cd /home/johanan/web-applications/wise-trade-application
./setup-local-frontend.sh
```

### Step 2: Start the Application

#### Option 1: Use Helper Scripts (Recommended)

**Terminal 1 - Backend:**
```bash
cd /home/johanan/web-applications/wise-trade-application
./start-backend.sh
```

**Terminal 2 - Frontend:**
```bash
cd /home/johanan/web-applications/wise-trade-application
./start-frontend.sh
```

#### Option 2: Manual Commands

**Terminal 1 - Backend:**
```bash
cd /home/johanan/web-applications/wise-trade-application/wise-Trade
source myenv/bin/activate
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

**Terminal 2 - Frontend:**
```bash
cd /home/johanan/web-applications/wise-trade-application/wise-Trade-Client
npm run dev
```

### Access Points:
- **Frontend**: http://localhost:3000
- **Backend API**: http://localhost:8000
- **API Documentation**: http://localhost:8000/docs

## Verification

1. **Backend**: Open http://localhost:8000/docs to see the API documentation
2. **Frontend**: Open http://localhost:3000 to see the application
3. **Test API**: Try making a request from the frontend to verify the proxy is working

## Troubleshooting

### Backend Issues

1. **Port 8000 already in use**:
   ```bash
   # Find and kill the process
   lsof -ti:8000 | xargs kill -9  # Linux/Mac
   # Or change the port in the uvicorn command
   uvicorn app.main:app --host 0.0.0.0 --port 8001 --reload
   ```

2. **MongoDB connection fails**:
   - Verify your `MONGO_URI` is correct
   - Check MongoDB Atlas IP whitelist (should include your IP or `0.0.0.0/0`)
   - Ensure network connectivity

3. **Missing environment variables**:
   - Check that all required variables are in `wise-Trade/.env`
   - Restart the backend after adding new variables

### Frontend Issues

1. **Port 3000 already in use**:
   ```bash
   # Find and kill the process
   lsof -ti:3000 | xargs kill -9  # Linux/Mac
   # Or change the port in vite.config.js
   ```

2. **API requests fail**:
   - Verify backend is running on port 8000
   - Check `VITE_API_URL` in frontend `.env` file
   - Check browser console for CORS errors
   - Verify backend CORS settings in `app/main.py`

3. **Module not found errors**:
   ```bash
   # Reinstall dependencies
   rm -rf node_modules package-lock.json
   npm install
   ```

## Development Tips

1. **Hot Reload**: Both backend (with `--reload`) and frontend (Vite default) support hot reload
2. **API Testing**: Use http://localhost:8000/docs for interactive API testing
3. **Logs**: Check terminal output for both backend and frontend logs
4. **Environment Variables**: Changes to `.env` files require restarting the services

## Stopping the Application

- Press `Ctrl+C` in each terminal to stop the services
- Or use `pkill` commands:
  ```bash
  pkill -f uvicorn  # Stop backend
  pkill -f vite     # Stop frontend
  ```

