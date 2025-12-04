# Wise Trade Application

## Semester Project — Integration with External API

---

# 1. Project Goals and Overview

## 1.1 Introduction

**Wise Trade** is an interactive web application designed to help users make informed investment decisions by combining real-time market data with AI-powered news analysis. The application enables users to track stocks, analyze financial news, and receive intelligent insights about market trends.

This project was developed as part of the Web Communication course semester project, demonstrating integration with multiple external APIs, real-time data exchange, and modern web development practices.

## 1.2 Project Objectives

The primary objectives of this project are:

- Design and implement a modern, responsive web application
- Integrate multiple external APIs for financial data and AI analysis
- Implement secure user authentication with multiple providers
- Enable real-time data updates without page reloading
- Apply proper security measures and error handling
- Create an intuitive and visually appealing user interface

## 1.3 Key Features

The application provides the following core features:

**User Management:**
- User registration with email verification
- Login with username/email and password
- Google OAuth integration for social login
- Password reset functionality
- User profile management

**Real-Time Data Exchange:**
- Live stock quotes with automatic updates
- Dynamic market movers display (gainers, losers, most active)
- Real-time AI-generated news analysis
- Asynchronous data fetching without page reload

**External API Integration:**
- Yahoo Finance API via RapidAPI for stock market data
- NewsAPI for financial news articles
- Anthropic Claude API for AI-powered analysis
- Google OAuth API for authentication

**Data Visualization:**
- Stock price displays with change indicators
- Market movers tables with sorting
- AI analysis results with structured formatting
- Responsive charts and data widgets

---

# 2. System Architecture

## 2.1 Architecture Overview

The application follows a modern client-server architecture with clear separation between frontend and backend components.

```
┌─────────────────────────────────────────────────────────────────┐
│                         CLIENT LAYER                            │
│                    (React + Vite + Tailwind)                    │
│   ┌─────────────┐  ┌─────────────┐  ┌─────────────┐            │
│   │  Dashboard  │  │   Stock     │  │    News     │            │
│   │    Page     │  │   Detail    │  │  Analysis   │            │
│   └─────────────┘  └─────────────┘  └─────────────┘            │
└─────────────────────────────────────────────────────────────────┘
                              │
                              │ HTTP/REST API
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                        SERVER LAYER                             │
│                    (FastAPI + Python)                           │
│   ┌─────────────┐  ┌─────────────┐  ┌─────────────┐            │
│   │    Auth     │  │   Stock     │  │     AI      │            │
│   │   Router    │  │   Router    │  │   Router    │            │
│   └─────────────┘  └─────────────┘  └─────────────┘            │
│          │                │                │                    │
│   ┌─────────────┐  ┌─────────────┐  ┌─────────────┐            │
│   │    Auth     │  │   Yahoo     │  │    API      │            │
│   │  Service    │  │  Finance    │  │   Agent     │            │
│   └─────────────┘  └─────────────┘  └─────────────┘            │
└─────────────────────────────────────────────────────────────────┘
                              │
              ┌───────────────┼───────────────┐
              │               │               │
              ▼               ▼               ▼
┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐
│    MongoDB      │  │  External APIs  │  │   SMTP Server   │
│   (Database)    │  │  (RapidAPI,     │  │   (Email)       │
│                 │  │   NewsAPI,      │  │                 │
│                 │  │   Claude)       │  │                 │
└─────────────────┘  └─────────────────┘  └─────────────────┘
```

## 2.2 Component Description

**Frontend (Client Layer):**
- Single Page Application built with React 18
- Vite as build tool for fast development
- Tailwind CSS for responsive styling
- React Router for client-side navigation
- Axios for HTTP requests to backend API

**Backend (Server Layer):**
- FastAPI framework for REST API endpoints
- Layered architecture: Routers → Services → Repositories → Models
- Asynchronous request handling for better performance
- JWT-based authentication system
- Integration layer for external APIs

**Data Layer:**
- MongoDB database for persistent storage
- Beanie ODM for async database operations
- Two main collections: users and auth_tokens

**External Services:**
- Yahoo Finance via RapidAPI for stock data
- NewsAPI for financial news
- Anthropic Claude for AI analysis
- Google OAuth for social authentication
- SMTP for email notifications

## 2.3 Data Flow

**User Authentication Flow:**
1. User submits registration form on frontend
2. Frontend sends POST request to `/api/users/signup`
3. Backend validates data and creates user in MongoDB
4. Backend generates verification token and sends email
5. User clicks verification link
6. Backend verifies token and activates account

**Stock Data Flow:**
1. User requests stock quote on frontend
2. Frontend calls `/api/stocks/quote/{symbol}`
3. Backend service calls Yahoo Finance API
4. Data is transformed to standard format
5. Response returned to frontend
6. UI updates dynamically without page reload

**AI Analysis Flow:**
1. User enters query on News Analysis page
2. Frontend sends request to `/api/ai/analyze-news`
3. Backend fetches relevant news from NewsAPI
4. News articles sent to Claude API for analysis
5. AI-generated analysis returned to frontend
6. Results displayed with structured formatting

---

# 3. Technologies Used

## 3.1 Backend Technologies

| Technology | Version | Purpose |
|------------|---------|---------|
| Python | 3.10+ | Programming language |
| FastAPI | Latest | Web framework for REST API |
| Uvicorn | Latest | ASGI server |
| MongoDB | 6.0+ | NoSQL database |
| Beanie | Latest | Async MongoDB ODM |
| Motor | Latest | Async MongoDB driver |
| Pydantic | 2.0+ | Data validation |
| python-jose | Latest | JWT token handling |
| passlib | Latest | Password hashing (bcrypt) |
| aiosmtplib | Latest | Async email sending |
| requests | Latest | HTTP client for APIs |
| authlib | Latest | OAuth implementation |
| anthropic | Latest | Claude AI SDK |

## 3.2 Frontend Technologies

| Technology | Version | Purpose |
|------------|---------|---------|
| React | 18.x | UI framework |
| Vite | 5.x | Build tool and dev server |
| React Router | 6.x | Client-side routing |
| Tailwind CSS | 3.x | Utility-first CSS framework |
| Axios | Latest | HTTP client |
| Recharts | Latest | Chart library |
| Lucide React | Latest | Icon library |

## 3.3 Infrastructure

| Technology | Purpose |
|------------|---------|
| Docker | Containerization |
| Docker Compose | Multi-container orchestration |
| Git/GitHub | Version control |
| MongoDB Atlas | Cloud database hosting |
| Vercel | Frontend deployment |

## 3.4 Development Tools

| Tool | Purpose |
|------|---------|
| VS Code / Cursor | Code editor |
| Postman | API testing |
| MongoDB Compass | Database GUI |
| npm | Package management (frontend) |
| pip | Package management (backend) |

---

# 4. API Integration and Endpoints

## 4.1 External APIs Used

### 4.1.1 Yahoo Finance API (via RapidAPI)

**Purpose:** Retrieve real-time stock market data

**Base URL:** `https://yahoo-finance174.p.rapidapi.com`

**Endpoints Used:**

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/web-crawling/api/yahoo-finance/markets/symbols` | GET | Get stock quotes |
| `/web-crawling/api/yahoo-finance/markets/trending` | GET | Get trending tickers |

**Authentication:** API Key in headers
```
x-rapidapi-key: {RAPIDAPI_KEY}
x-rapidapi-host: yahoo-finance174.p.rapidapi.com
```

**Rate Limiting:** Handled with fallback to mock data for common symbols

**Error Handling:**
- Timeout: 10 seconds
- Retry on failure with exponential backoff
- Fallback to cached/mock data when rate limited

### 4.1.2 NewsAPI

**Purpose:** Fetch financial and business news articles

**Base URL:** `https://newsapi.org/v2`

**Endpoints Used:**

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/top-headlines` | GET | Get top news by category |
| `/everything` | GET | Search all news articles |

**Parameters:**
- `category`: business, technology, general
- `country`: us (United States)
- `q`: Search query
- `pageSize`: Number of results (max 100)
- `apiKey`: API authentication

**Error Handling:**
- SSL verification with fallback
- Timeout: 5 seconds
- Graceful error messages returned to client

### 4.1.3 Anthropic Claude API

**Purpose:** AI-powered news analysis and market insights

**Model Used:** claude-3-5-sonnet-20241022

**Features:**
- Tool calling for structured data retrieval
- Markdown-formatted analysis output
- JSON extraction for structured market impact data

**Integration Pattern:**
```python
# Agent-based tool execution
tools = [
    "fetch_top_financial_headlines",
    "search_financial_news", 
    "fetch_stock_news"
]
# AI analyzes news and provides structured insights
```

**Caching:** In-memory cache with 5-minute TTL to reduce API calls

### 4.1.4 Google OAuth 2.0

**Purpose:** Social login authentication

**Endpoints Used:**
- Authorization: `https://accounts.google.com/o/oauth2/auth`
- Token Exchange: `https://accounts.google.com/o/oauth2/token`
- User Info: `https://www.googleapis.com/oauth2/v2/userinfo`

**Scopes:** `openid profile email`

**Flow:** Authorization Code Flow with PKCE

## 4.2 Internal REST API Endpoints

### 4.2.1 User Management Endpoints

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| POST | `/api/users/signup` | Register new user | No |
| POST | `/api/users/get-user/{id}` | Get user by ID | No |
| GET | `/api/users/` | List all users | No |
| DELETE | `/api/users/{id}` | Delete user | No |

**Signup Request Body:**
```json
{
  "username": "string",
  "first_name": "string",
  "last_name": "string",
  "email": "string",
  "password": "string"
}
```

**Signup Response:**
```json
{
  "id": "string",
  "username": "string",
  "email": "string",
  "first_name": "string",
  "last_name": "string",
  "is_verified": false,
  "is_active": false,
  "message": "User created successfully"
}
```

### 4.2.2 Authentication Endpoints

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| POST | `/api/auth/login` | User login | No |
| GET | `/api/auth/verify-email` | Verify email token | No |
| POST | `/api/auth/forgot-password` | Request password reset | No |
| POST | `/api/auth/reset-password` | Reset password | No |
| POST | `/api/auth/resend-verification` | Resend verification | No |
| GET | `/api/auth/me` | Get current user | Yes (Bearer) |
| GET | `/api/auth/google/login` | Initiate Google OAuth | No |
| GET | `/api/auth/google/callback` | OAuth callback | No |
| GET | `/api/auth/google/me` | Get Google user | Yes (Cookie) |
| POST | `/api/auth/google/logout` | Logout Google user | No |

**Login Request:**
```json
{
  "username": "string (email or username)",
  "password": "string"
}
```

**Login Response:**
```json
{
  "token": "jwt_access_token",
  "token_type": "bearer",
  "user": {
    "sub": "user_id",
    "first_name": "string",
    "last_name": "string",
    "email": "string"
  }
}
```

### 4.2.3 Stock Data Endpoints

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| GET | `/api/stocks/quote/{symbol}` | Get stock quote | No |
| GET | `/api/stocks/search` | Search stocks | No |
| GET | `/api/stocks/market-movers` | Get market movers | No |
| GET | `/api/stocks/profile/{symbol}` | Get company profile | No |
| GET | `/api/stocks/candles/{symbol}` | Get price history | No |

**Quote Response Example:**
```json
{
  "symbol": "AAPL",
  "data": {
    "Global Quote": {
      "01. symbol": "AAPL",
      "02. open": "180.50",
      "03. high": "182.30",
      "04. low": "179.80",
      "05. price": "181.25",
      "06. volume": "52000000",
      "08. previous close": "180.00",
      "09. change": "1.25",
      "10. change percent": "0.69%"
    }
  }
}
```

**Market Movers Response:**
```json
{
  "top_gainers": [
    {
      "ticker": "XYZ",
      "price": "45.50",
      "change_amount": "5.25",
      "change_percentage": "13.04%",
      "volume": "15000000"
    }
  ],
  "top_losers": [...],
  "most_actively_traded": [...]
}
```

### 4.2.4 AI Analysis Endpoints

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| GET | `/api/ai/analyze-news/{query}` | Analyze news (path) | No |
| GET | `/api/ai/analyze-news?query=` | Analyze news (query) | No |
| POST | `/api/ai/analyze-news` | Analyze news (body) | No |
| GET | `/api/ai/market-impact` | Get impactful news | No |

**Analysis Response:**
```json
{
  "analysis": "## Market Analysis\n\n### 1. Most Impactful News...",
  "query": "tesla"
}
```

**Market Impact Response:**
```json
{
  "success": true,
  "news_items": [
    {
      "rank": 1,
      "title": "News headline",
      "impact_level": "high",
      "impact_direction": "positive",
      "why_it_matters": "Explanation...",
      "affected_sectors": ["Technology"],
      "affected_companies": ["AAPL", "MSFT"],
      "trading_insight": "Consider...",
      "source": "Reuters"
    }
  ]
}
```

---

# 5. Database Schema

## 5.1 Database Overview

The application uses MongoDB, a NoSQL document database, for data persistence. MongoDB was chosen for:
- Flexible schema design
- Native JSON document storage
- High performance for read operations
- Easy horizontal scaling
- Excellent Python integration via Motor/Beanie

## 5.2 Collections

### 5.2.1 Users Collection

**Collection Name:** `users`

**Document Structure:**

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| _id | ObjectId | Yes | Primary key (auto-generated) |
| username | String | Yes | Unique username |
| first_name | String | Yes | User's first name |
| last_name | String | Yes | User's last name |
| email | String | Yes | Unique email address |
| hashed_password | String | No | Bcrypt hashed password |
| is_active | Boolean | Yes | Account active status |
| is_super_Admin | Boolean | Yes | Admin privileges flag |
| is_verified | Boolean | Yes | Email verification status |
| reset_token | String | No | Password reset token |
| google_id | String | No | Google OAuth user ID |
| profile_picture | String | No | Profile picture URL |
| auth_provider | String | Yes | "email" or "google" |
| created_at | DateTime | Yes | Account creation time |
| updated_at | DateTime | Yes | Last update time |

**Sample Document:**
```json
{
  "_id": ObjectId("6571a2b3c4d5e6f7g8h9i0j1"),
  "username": "johndoe",
  "first_name": "John",
  "last_name": "Doe",
  "email": "john@example.com",
  "hashed_password": "$2b$12$...",
  "is_active": true,
  "is_super_Admin": false,
  "is_verified": true,
  "reset_token": null,
  "google_id": null,
  "profile_picture": null,
  "auth_provider": "email",
  "created_at": "2024-12-04T10:30:00Z",
  "updated_at": "2024-12-04T10:30:00Z"
}
```

**Indexes:**
- `_id`: Primary key index (automatic)
- `email`: Unique index for fast lookup and constraint
- `username`: Unique index for fast lookup and constraint

### 5.2.2 Auth Tokens Collection

**Collection Name:** `auth_tokens`

**Document Structure:**

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| _id | ObjectId | Yes | Primary key (auto-generated) |
| token | String | Yes | JWT token string |
| token_type | String | Yes | Type of token |
| user_id | String | Yes | Associated user ID |
| created_at | DateTime | Yes | Token creation time |
| expires_at | DateTime | Yes | Token expiration time |

**Token Types:**
- `access` - Short-lived access token (30 minutes)
- `refresh` - Long-lived refresh token (7 days)
- `email_verification` - Email verification token (15 minutes)
- `password_reset` - Password reset token (15 minutes)

**Sample Document:**
```json
{
  "_id": ObjectId("6571b2c3d4e5f6g7h8i9j0k1"),
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "token_type": "email_verification",
  "user_id": "6571a2b3c4d5e6f7g8h9i0j1",
  "created_at": "2024-12-04T10:30:00Z",
  "expires_at": "2024-12-04T10:45:00Z"
}
```

**Indexes:**
- `_id`: Primary key index (automatic)
- `token`: Index for fast token lookup
- `user_id`: Index for finding user's tokens

## 5.3 Entity Relationship Diagram

```
┌─────────────────────────────────────────┐
│                 USERS                   │
├─────────────────────────────────────────┤
│ _id (PK)          : ObjectId           │
│ username          : String (Unique)     │
│ email             : String (Unique)     │
│ first_name        : String              │
│ last_name         : String              │
│ hashed_password   : String (Nullable)   │
│ is_active         : Boolean             │
│ is_verified       : Boolean             │
│ is_super_Admin    : Boolean             │
│ google_id         : String (Nullable)   │
│ profile_picture   : String (Nullable)   │
│ auth_provider     : String              │
│ reset_token       : String (Nullable)   │
│ created_at        : DateTime            │
│ updated_at        : DateTime            │
└─────────────────────────────────────────┘
                    │
                    │ 1:N
                    ▼
┌─────────────────────────────────────────┐
│              AUTH_TOKENS                │
├─────────────────────────────────────────┤
│ _id (PK)          : ObjectId           │
│ token             : String              │
│ token_type        : String              │
│ user_id (FK)      : String              │
│ created_at        : DateTime            │
│ expires_at        : DateTime            │
└─────────────────────────────────────────┘
```

## 5.4 CRUD Operations

### Create Operations
- User registration creates new user document
- Login/verification creates auth token documents
- Password reset creates reset token

### Read Operations
- Login reads user by email/username
- Token verification reads token by token string
- Profile view reads user by ID

### Update Operations
- Email verification updates is_verified and is_active
- Password reset updates hashed_password
- Profile edit updates user fields

### Delete Operations
- Token deletion after verification/reset
- User deletion removes user document
- Session logout deletes access token

---

# 6. Security Implementation

## 6.1 Authentication Security

**Password Hashing:**
- Algorithm: bcrypt
- Library: passlib
- Automatic salt generation
- Cost factor prevents brute-force attacks

**JWT Tokens:**
- Algorithm: HS256 (HMAC-SHA256)
- Secret key stored in environment variables
- Short expiration for access tokens (30 minutes)
- Longer expiration for refresh tokens (7 days)

**Token Storage:**
- Access tokens stored in database for tracking
- Verification tokens deleted after use
- HTTP-only cookies for Google OAuth tokens

## 6.2 API Key Protection

All sensitive credentials stored in environment variables:

```bash
# .env file (example)
MONGO_URI=mongodb+srv://...
SECRET_KEY=your-secret-key
RAPIDAPI_KEY=your-api-key
NEWS_API_KEY=your-api-key
CLAUDE_API_KEY=your-api-key
GOOGLE_CLIENT_ID=your-client-id
GOOGLE_CLIENT_SECRET=your-secret
SMTP_PASSWORD=your-password
```

**Security Measures:**
- `.env` file excluded from version control
- `.env.example` provided with placeholder values
- API keys never exposed to frontend
- Backend proxies all external API calls

## 6.3 Input Validation

**Backend Validation:**
- Pydantic schemas validate all request data
- Email format validation
- Password strength requirements
- SQL/NoSQL injection prevention via ODM

**Frontend Validation:**
- Form validation before submission
- Email format checking
- Required field validation
- Real-time validation feedback

## 6.4 CORS Configuration

```python
app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:3000",
        "http://127.0.0.1:3000",
        "https://wise-trade-client.vercel.app"
    ],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
```

## 6.5 Additional Security Measures

- HTTPS enforcement in production
- HTTP-only cookies for sensitive tokens
- SameSite cookie attribute for CSRF protection
- Rate limiting via API provider limits
- Error messages don't reveal sensitive information

---

# 7. Testing Instructions

## 7.1 Backend Testing

**API Testing with Swagger UI:**
1. Start the backend server
2. Navigate to `http://localhost:8000/docs`
3. Use interactive documentation to test endpoints
4. Authenticate using the "Authorize" button for protected routes

**Manual Testing Script:**
```python
# wise-Trade/test/test_api.py
import requests

url = "http://localhost:8000/api"

# Test user registration
response = requests.post(f"{url}/users/signup", json={
    "username": "testuser",
    "first_name": "Test",
    "last_name": "User",
    "email": "test@example.com",
    "password": "password123"
})
print(response.json())

# Test login
response = requests.post(f"{url}/auth/login", json={
    "username": "test@example.com",
    "password": "password123"
})
print(response.json())

# Test stock quote
response = requests.get(f"{url}/stocks/quote/AAPL")
print(response.json())
```

**Security Testing:**
```python
# wise-Trade/test/test-security.py
from app.core.security import security_manager

# Test token creation and verification
token = security_manager.create_access_token({"sub": "test_user"})
decoded = security_manager.decode_token(token)
print(decoded)
```

## 7.2 Frontend Testing

**Development Mode Testing:**
1. Start frontend with `npm run dev`
2. Open browser console for error monitoring
3. Test all user flows:
   - Registration
   - Login
   - Stock search
   - News analysis

**Browser Testing:**
- Chrome DevTools for network inspection
- React DevTools for component debugging
- Test responsive design on different screen sizes

## 7.3 Integration Testing

**Test User Flow:**
1. Register new user
2. Check email for verification link
3. Click verification link
4. Login with credentials
5. Search for stocks
6. View AI news analysis
7. Logout

**Test External APIs:**
1. Verify stock quotes load correctly
2. Confirm market movers display
3. Test AI analysis with different queries
4. Verify error handling when APIs fail

---

# 8. Deployment Instructions

## 8.1 Prerequisites

**Required Software:**
- Python 3.10 or higher
- Node.js 18 or higher
- npm (comes with Node.js)
- MongoDB (local or Atlas account)
- Git

## 8.2 Environment Setup

### Backend Environment Variables

Create `wise-Trade/.env`:

```bash
# MongoDB Configuration
MONGO_URI=mongodb+srv://username:password@cluster.mongodb.net/
MONGO_DATABASE=wise_trade

# JWT Configuration
SECRET_KEY=your-secret-key-min-32-characters
REFRESH_SECRET_KEY=your-refresh-secret-key
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=30
REFRESH_TOKEN_EXPIRE_DAYS=7

# SMTP Configuration (Gmail example)
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your-email@gmail.com
SMTP_PASSWORD=your-app-password

# Frontend URL
FRONTEND_URL=http://localhost:3000

# External APIs
NEWS_API_KEY=your-newsapi-key
RAPIDAPI_KEY=your-rapidapi-key
RAPIDAPI_HOST=yahoo-finance174.p.rapidapi.com

# AI Configuration
CLAUDE_API_KEY=your-anthropic-api-key
CLAUDE_MODEL=claude-3-5-sonnet-20241022

# Google OAuth (optional)
GOOGLE_CLIENT_ID=your-google-client-id
GOOGLE_CLIENT_SECRET=your-google-client-secret
GOOGLE_REDIRECT_URI=http://127.0.0.1:8000/api/auth/google/callback
```

### Frontend Environment Variables

Create `wise-Trade-Client/.env`:

```bash
VITE_API_URL=http://localhost:8000
```

## 8.3 Local Installation

### Step 1: Clone Repository

```bash
git clone https://github.com/your-repo/wise-trade-application.git
cd wise-trade-application
```

### Step 2: Backend Setup

```bash
# Navigate to backend directory
cd wise-Trade

# Create virtual environment
python3 -m venv myenv

# Activate virtual environment
# On Linux/Mac:
source myenv/bin/activate
# On Windows:
myenv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Create .env file with your configuration
cp .env.example .env
# Edit .env with your values
```

### Step 3: Frontend Setup

```bash
# Navigate to frontend directory
cd ../wise-Trade-Client

# Install dependencies
npm install

# Create .env file
echo "VITE_API_URL=http://localhost:8000" > .env
```

### Step 4: Start Application

**Terminal 1 - Backend:**
  ```bash
  cd wise-Trade
  source myenv/bin/activate
  uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
  ```

**Terminal 2 - Frontend:**
  ```bash
  cd wise-Trade-Client
  npm run dev
  ```

### Step 5: Access Application

- Frontend: http://localhost:3000
- Backend API: http://localhost:8000
- API Documentation: http://localhost:8000/docs

## 8.4 Docker Deployment

### Using Docker Compose

  ```bash
# From project root
docker-compose up --build
  ```

### Manual Docker Commands

  ```bash
# Build backend
cd wise-Trade
docker build -t wise-trade-backend .

# Build frontend
cd ../wise-Trade-Client
docker build -t wise-trade-frontend .

# Run containers
docker run -d -p 8000:8000 --env-file .env wise-trade-backend
docker run -d -p 3000:3000 wise-trade-frontend
```

## 8.5 Production Deployment

**Backend (Cloud Server/Heroku/Railway):**
1. Set all environment variables
2. Configure MongoDB Atlas IP whitelist
3. Deploy with production ASGI server

**Frontend (Vercel/Netlify):**
1. Connect GitHub repository
2. Set VITE_API_URL to production backend URL
3. Deploy automatically on push

---

# 9. Challenges and Solutions

## 9.1 API Rate Limiting

**Challenge:** Yahoo Finance API has strict rate limits that could break the application.

**Solution:** Implemented fallback mock data system for popular stock symbols. When API returns error or times out, the application returns realistic simulated data to maintain functionality.

## 9.2 SSL Certificate Issues in WSL

**Challenge:** SSL verification fails in some WSL environments.

**Solution:** Implemented SSL verification with automatic fallback:
```python
try:
    response = requests.get(url, verify=True)
except SSLError:
    response = requests.get(url, verify=False)
```

## 9.3 Async Email Sending

**Challenge:** Email sending blocked API responses, causing slow user experience.

**Solution:** Implemented FastAPI BackgroundTasks for non-blocking email delivery. User receives immediate response while email sends in background.

## 9.4 AI Response Formatting

**Challenge:** Claude API responses varied in format, making parsing difficult.

**Solution:** Created structured prompts with explicit format requirements and implemented regex-based JSON extraction with multiple fallback strategies.

## 9.5 Google OAuth State Management

**Challenge:** OAuth flow required session state across redirects.

**Solution:** Added SessionMiddleware to FastAPI and stored redirect URLs in session for proper flow completion.

---

# 10. Conclusions and Future Improvements

## 10.1 Project Summary

The Wise Trade application successfully demonstrates:

- Modern full-stack web development with React and FastAPI
- Integration with multiple external APIs (Yahoo Finance, NewsAPI, Claude AI, Google OAuth)
- Secure user authentication with JWT and OAuth 2.0
- Real-time data updates without page reloading
- Responsive and intuitive user interface
- Proper error handling and security measures

## 10.2 Learning Outcomes

Through this project, we developed skills in:

- Designing layered backend architecture
- Implementing RESTful API design patterns
- Integrating and managing multiple external APIs
- Handling authentication and authorization
- Building responsive React applications
- Managing asynchronous operations
- Deploying containerized applications

## 10.3 Future Improvements

**Planned Enhancements:**

1. **WebSocket Integration** - Real-time stock price updates using WebSocket connections instead of polling

2. **Portfolio Management** - Allow users to create and track virtual portfolios with performance analytics

3. **Price Alerts** - Notification system for price movements using email or push notifications

4. **Historical Charts** - Interactive candlestick charts with technical indicators

5. **Social Features** - User comments and discussions on stocks, following other users

6. **Mobile Application** - React Native app for iOS and Android

7. **Machine Learning** - Custom ML models for price prediction alongside Claude analysis

8. **Caching Layer** - Redis caching for improved performance and reduced API calls

## 10.4 Team Contributions

| Team Member | Responsibilities |
|-------------|-----------------|
| Member 1 | Backend development, API integration |
| Member 2 | Frontend development, UI/UX design |
| Member 3 | Database design, authentication |
| Member 4 | Testing, documentation, deployment |

---

# Appendix A: Project Repository Structure

```
wise-trade-application/
├── wise-Trade/                    # Backend
│   ├── app/
│   │   ├── core/                  # Configuration, security, database
│   │   ├── models/                # MongoDB document models
│   │   ├── repositories/          # Data access layer
│   │   ├── services/              # Business logic
│   │   ├── routers/               # API endpoints
│   │   ├── schemas/               # Pydantic schemas
│   │   ├── LLM/                   # AI agent integration
│   │   ├── utils/                 # Helpers and templates
│   │   └── main.py                # Application entry point
│   ├── test/                      # Test scripts
│   ├── requirements.txt           # Python dependencies
│   ├── Dockerfile                 # Container configuration
│   └── README.md
│
├── wise-Trade-Client/             # Frontend
│   ├── src/
│   │   ├── components/            # React components
│   │   ├── pages/                 # Page components
│   │   ├── services/              # API service layer
│   │   ├── hooks/                 # Custom React hooks
│   │   ├── App.jsx                # Main app component
│   │   └── main.jsx               # Entry point
│   ├── package.json               # npm dependencies
│   ├── vite.config.js             # Vite configuration
│   ├── tailwind.config.js         # Tailwind configuration
│   └── Dockerfile
│
├── docker-compose.yml             # Multi-container setup
├── RUN_LOCALLY.md                 # Local setup guide
└── README.md                      # Project overview
```

---

# Appendix B: API Keys and Services Setup

## B.1 RapidAPI (Yahoo Finance)

1. Create account at https://rapidapi.com
2. Subscribe to Yahoo Finance API
3. Copy API key from dashboard
4. Add to `RAPIDAPI_KEY` in .env

## B.2 NewsAPI

1. Register at https://newsapi.org
2. Get free API key
3. Add to `NEWS_API_KEY` in .env

## B.3 Anthropic (Claude AI)

1. Sign up at https://console.anthropic.com
2. Generate API key
3. Add to `CLAUDE_API_KEY` in .env

## B.4 Google OAuth

1. Go to Google Cloud Console
2. Create new project
3. Enable Google+ API
4. Create OAuth 2.0 credentials
5. Add authorized redirect URIs
6. Copy Client ID and Secret to .env

## B.5 MongoDB Atlas

1. Create free account at https://mongodb.com/atlas
2. Create new cluster
3. Create database user
4. Whitelist IP addresses
5. Get connection string
6. Add to `MONGO_URI` in .env

---

**Document Version:** 1.0  
**Last Updated:** December 2024  
**Course:** Web Communication  
**Semester:** Fall 2024
