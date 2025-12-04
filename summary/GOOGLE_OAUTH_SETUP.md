# Google OAuth2 Authentication Setup Guide

## Overview

This guide explains how to set up and use Google OAuth2 authentication in the Wise Trade backend.

## Prerequisites

1. Google Cloud Console account
2. Python environment with required packages installed
3. FastAPI application running

## Step 1: Google Cloud Console Setup

### 1.1 Create OAuth2 Credentials

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select an existing one
3. Navigate to **APIs & Services** → **Credentials**
4. Click **Create Credentials** → **OAuth Client ID**

### 1.2 Configure OAuth Consent Screen

1. If prompted, configure the OAuth Consent Screen:
   - **User Type**: External (for public apps) or Internal (for organization apps)
   - **App Name**: Your application name (e.g., "Wise Trade")
   - **User Support Email**: Your email
   - **Developer Contact**: Your email
   - Click **Save and Continue**

2. Add scopes:
   - `openid`
   - `profile`
   - `email`
   - Click **Save and Continue**

3. Add test users (if in testing mode):
   - Add your email address
   - Click **Save and Continue**

### 1.3 Create OAuth Client ID

1. **Application Type**: Select **Web application**
2. **Name**: Enter a name (e.g., "Wise Trade Backend")
3. **Authorized JavaScript origins**:
   - For local development: `http://127.0.0.1:8001`
   - For production: Your domain (e.g., `https://api.yourdomain.com`)
4. **Authorized redirect URIs**:
   - For local development: `http://127.0.0.1:8001/api/auth/google/callback`
   - For production: `https://api.yourdomain.com/api/auth/google/callback`
5. Click **Create**

### 1.4 Download Credentials

1. After creating, you'll see your **Client ID** and **Client Secret**
2. Copy these values (you'll need them for `.env` file)

## Step 2: Environment Variables

Add the following to your `.env` file:

```env
# Google OAuth2 Configuration
GOOGLE_CLIENT_ID=your-client-id-here.apps.googleusercontent.com
GOOGLE_CLIENT_SECRET=your-client-secret-here
GOOGLE_REDIRECT_URI=http://127.0.0.1:8001/api/auth/google/callback
GOOGLE_AUTHORIZED_ORIGINS=http://127.0.0.1:8001,http://localhost:3000

# Frontend URL (where to redirect after login)
FRONTEND_URL=http://localhost:3000

# Secret Key (for session management)
SECRET_KEY=your-secret-key-here
```

**Important Notes:**
- `GOOGLE_REDIRECT_URI` must match exactly what you set in Google Cloud Console
- For production, use HTTPS URLs
- `SECRET_KEY` should be a long, random string (use `openssl rand -hex 32`)

## Step 3: Install Dependencies

The required packages are already in `requirements.txt`:
- `authlib==1.3.0` - OAuth2 client library
- `google-auth==2.41.1` - Google authentication
- `itsdangerous==2.2.0` - Secure session management

Install them:
```bash
pip install -r requirements.txt
```

## Step 4: API Endpoints

### 4.1 Login Endpoint

**GET** `/api/auth/google/login`

Initiates Google OAuth flow. Redirects user to Google consent screen.

**Usage:**
```javascript
// Frontend: Redirect user to this URL
window.location.href = 'http://localhost:8001/api/auth/google/login';
```

### 4.2 Callback Endpoint

**GET** `/api/auth/google/callback`

Handles Google OAuth callback. This is automatically called by Google after user authorization.

**Flow:**
1. User authorizes on Google
2. Google redirects to this endpoint with authorization code
3. Backend exchanges code for access token
4. Backend fetches user info from Google
5. Backend creates/updates user in database
6. Backend sets JWT token as HTTP-only cookie
7. User is redirected to frontend

### 4.3 Get Current User

**GET** `/api/auth/google/me`

Get current authenticated user info from cookie.

**Usage:**
```javascript
// Frontend: Fetch user info
fetch('http://localhost:8001/api/auth/google/me', {
  credentials: 'include'  // Important: Include cookies
})
.then(res => res.json())
.then(data => console.log(data));
```

**Response:**
```json
{
  "user_id": "507f1f77bcf86cd799439011",
  "username": "johndoe",
  "email": "john@example.com",
  "first_name": "John",
  "last_name": "Doe",
  "profile_picture": "https://lh3.googleusercontent.com/...",
  "auth_provider": "google",
  "is_verified": true
}
```

### 4.4 Logout Endpoint

**POST** `/api/auth/google/logout`

Logout user by clearing access token cookie.

**Usage:**
```javascript
fetch('http://localhost:8001/api/auth/google/logout', {
  method: 'POST',
  credentials: 'include'
});
```

## Step 5: Protecting Routes with Google Auth

### Using Cookie-Based Authentication

```python
from app.routers.auth import get_current_user_from_cookie

@router.get("/protected")
async def protected_route(
    user: dict = Depends(get_current_user_from_cookie)
):
    """
    Protected route that requires Google authentication.
    User info is automatically extracted from cookie.
    """
    return {
        "message": f"Hello {user['email']}!",
        "user_id": user["user_id"]
    }
```

### Using Both Bearer Token and Cookie

```python
from fastapi import Cookie, Depends
from typing import Optional
from app.core.security import security_manager

@router.get("/flexible-auth")
async def flexible_auth_route(
    bearer_token: Optional[str] = Depends(bearer_scheme),
    cookie_token: Optional[str] = Cookie(None)
):
    """
    Route that accepts either Bearer token or Cookie.
    """
    token = bearer_token.credentials if bearer_token else cookie_token
    
    if not token:
        raise HTTPException(401, "Not authenticated")
    
    user_data = security_manager.get_current_user_from_cookie(token)
    return {"user": user_data}
```

## Step 6: Frontend Integration

### 6.1 Login Button

```javascript
// React example
const handleGoogleLogin = () => {
  // Redirect to Google login endpoint
  window.location.href = 'http://localhost:8001/api/auth/google/login';
};
```

### 6.2 Check Authentication Status

```javascript
// Check if user is authenticated
const checkAuth = async () => {
  try {
    const response = await fetch('http://localhost:8001/api/auth/google/me', {
      credentials: 'include'  // Important!
    });
    
    if (response.ok) {
      const user = await response.json();
      console.log('User is authenticated:', user);
      return user;
    } else {
      console.log('User is not authenticated');
      return null;
    }
  } catch (error) {
    console.error('Auth check failed:', error);
    return null;
  }
};
```

### 6.3 Making Authenticated Requests

```javascript
// All requests should include credentials
fetch('http://localhost:8001/api/protected-route', {
  credentials: 'include'  // Sends cookies automatically
})
.then(res => res.json())
.then(data => console.log(data));
```

## Step 7: Production Deployment

### 7.1 Update Environment Variables

```env
GOOGLE_CLIENT_ID=your-production-client-id
GOOGLE_CLIENT_SECRET=your-production-client-secret
GOOGLE_REDIRECT_URI=https://api.yourdomain.com/api/auth/google/callback
FRONTEND_URL=https://yourdomain.com
```

### 7.2 Update Google Cloud Console

1. Add production URLs to **Authorized JavaScript origins**:
   - `https://api.yourdomain.com`
   - `https://yourdomain.com`

2. Add production redirect URI:
   - `https://api.yourdomain.com/api/auth/google/callback`

### 7.3 CORS Configuration

Update `main.py` CORS settings:

```python
app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "https://yourdomain.com",
        "https://www.yourdomain.com"
    ],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
```

### 7.4 Cookie Security

Cookies are automatically set with:
- `httponly=True` - Prevents JavaScript access (XSS protection)
- `secure=True` - Only sent over HTTPS (in production)
- `samesite="lax"` - CSRF protection

## Architecture Overview

### Authentication Flow

```
1. User clicks "Login with Google"
   ↓
2. Frontend → GET /api/auth/google/login
   ↓
3. Backend redirects → Google Consent Screen
   ↓
4. User authorizes on Google
   ↓
5. Google redirects → GET /api/auth/google/callback?code=...
   ↓
6. Backend exchanges code for token
   ↓
7. Backend fetches user info from Google
   ↓
8. Backend creates/updates user in database
   ↓
9. Backend sets JWT token as HTTP-only cookie
   ↓
10. Backend redirects → Frontend (with cookie set)
    ↓
11. User is authenticated!
```

### User Model Updates

The `User` model now supports:
- `google_id`: Google user ID (sub claim)
- `profile_picture`: Google profile picture URL
- `auth_provider`: "email" or "google"
- `hashed_password`: Optional (None for Google OAuth users)

### Security Features

1. **HTTP-Only Cookies**: Prevents XSS attacks
2. **Secure Cookies**: Only sent over HTTPS in production
3. **SameSite Protection**: CSRF protection
4. **JWT Tokens**: Stateless authentication
5. **Token Expiration**: Tokens expire after 1 hour (configurable)

## Troubleshooting

### Issue: "Redirect URI mismatch"

**Solution**: Ensure `GOOGLE_REDIRECT_URI` in `.env` exactly matches the redirect URI in Google Cloud Console.

### Issue: "Invalid client"

**Solution**: Check that `GOOGLE_CLIENT_ID` and `GOOGLE_CLIENT_SECRET` are correct.

### Issue: Cookies not being sent

**Solution**: 
- Ensure `credentials: 'include'` in fetch requests
- Check CORS settings allow credentials
- Verify cookie domain/path settings

### Issue: "Session expired"

**Solution**: 
- Tokens expire after 1 hour
- User needs to login again
- Consider implementing refresh tokens

## Testing

### Test Login Flow

1. Start backend: `uvicorn app.main:app --reload`
2. Visit: `http://localhost:8001/api/auth/google/login`
3. Complete Google login
4. Should redirect back with cookie set
5. Test protected route: `http://localhost:8001/api/auth/google/me`

### Test with Frontend

1. Frontend redirects to `/api/auth/google/login`
2. After Google auth, user redirected to frontend
3. Frontend can call `/api/auth/google/me` to get user info
4. All subsequent requests include cookie automatically

## Additional Resources

- [Google OAuth2 Documentation](https://developers.google.com/identity/protocols/oauth2)
- [Authlib Documentation](https://docs.authlib.org/)
- [FastAPI Security](https://fastapi.tiangolo.com/tutorial/security/)

