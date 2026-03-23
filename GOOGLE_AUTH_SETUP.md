# Manabus App - Authentication & Google Login Setup Guide

## ✅ Completed Fixes

### 1. **App Name Changed**
- ✅ Frontend app title changed from "Transitra" to "manabus"
- ✅ Login screen app name updated to "manabus"
- ✅ Logo created and available at: `frontend/assets/images/manabus_logo.svg`

### 2. **Login Endpoint Fixed**
- ✅ Frontend endpoint updated from `/auth/login` to `/auth/login-password` for password-based authentication
- **Issue**: Frontend was calling the wrong REST endpoint
- **Fix**: AuthApiService.login() now properly calls `/auth/login-password` instead of `/auth/login`
- **File**: `frontend/lib/core/services/auth_api_service.dart`

---

## 🔐 Google Authentication Setup

### Overview
The app supports 3 authentication methods:
1. **OTP-based Login** - Phone number + OTP verification
2. **Password-based Login** - Email/Username + Password
3. **Google Sign-In** - OAuth 2.0 via Google

### Prerequisites
You need:
- Google Cloud Project with OAuth 2.0 credentials configured
- Google Client ID for both Web and Mobile platforms

### Step-by-Step Setup

#### Step 1: Create Google Cloud Project
1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select existing
3. Enable "Google+ API" and "Google Sign-In API"

#### Step 2: Create OAuth 2.0 Credentials

**For Web (Backend)**
1. Go to Credentials → Create Credentials → OAuth 2.0 Client ID
2. Choose "Web application"
3. Add authorized JavaScript origins:
   - `http://localhost:5050`
   - `http://localhost:8095` (PUBLIC_APP_URL)
   - Your production domain
4. Copy the **Client ID**

**For Android (Flutter)**
1. Get your app's signing certificate SHA-1 fingerprint
   ```bash
   cd frontend
   flutter run -d android --release
   # Or use keytool if you have Android SDK
   keytool -exportcert -alias androiddebugkey -keystore ~/.android/debug.keystore -list -v
   ```
2. Create OAuth 2.0 Client ID for "Android"
3. Add your package name: `com.manabus.app` (or your app's package name)
4. Add the SHA-1 fingerprint

**For iOS (Flutter)**
1. Create OAuth 2.0 Client ID for "iOS"
2. Add Bundle ID: `com.manabus.app` (or your app's bundle ID)

#### Step 3: Configure Backend Environment (.env)
Create or update `backend/.env`:

```env
# ... other configuration ...

# Google OAuth
GOOGLE_CLIENT_ID=YOUR_WEB_OAUTH_CLIENT_ID
# Example: 123456789-abc123def456ghi.apps.googleusercontent.com

# JWT Configuration
JWT_SECRET=your_secure_jwt_secret_key_here_min_32_chars

# ... rest of configuration ...
```

#### Step 4: Configure Frontend
The Flutter frontend uses `google_sign_in` package (already in pubspec.yaml).

**For Android** (android/app/build.gradle):
```gradle
defaultConfig {
    // ... other config ...
    minSdkVersion 21
}
```

**For iOS** (ios/Runner/Info.plist):
```xml
<dict>
    <key>GIDClientID</key>
    <string>YOUR_IOS_OAUTH_CLIENT_ID</string>
    <!-- ... -->
</dict>
```

#### Step 5: Test Google Login

**Backend API Test:**
```bash
# Get your Google ID token from frontend
# Then test backend endpoint:
curl -X POST http://localhost:5050/api/auth/google \
  -H "Content-Type: application/json" \
  -d '{
    "idToken": "YOUR_GOOGLE_ID_TOKEN"
  }'
```

**Expected Response:**
```json
{
  "user": {
    "id": "user_uuid",
    "name": "User Name",
    "email": "user@example.com",
    "phoneNumber": null,
    "username": null,
    "authProvider": "google"
  },
  "token": "jwt_token_for_authenticated_requests"
}
```

---

## 🧪 Testing the Auth System

### Test OTP Login
```bash
# 1. Send OTP
curl -X POST http://localhost:5050/api/auth/send-otp \
  -H "Content-Type: application/json" \
  -d '{"phoneNumber": "+919876543210"}'

# 2. Verify OTP (use the OTP from logs/SMS)
curl -X POST http://localhost:5050/api/auth/verify-otp \
  -H "Content-Type: application/json" \
  -d '{"phoneNumber": "+919876543210", "otp": "123456"}'
```

### Test Password Login
```bash
curl -X POST http://localhost:5050/api/auth/login-password \
  -H "Content-Type: application/json" \
  -d '{
    "identifier": "username_or_email",
    "password": "password123"
  }'
```

### Test Password Registration
```bash
curl -X POST http://localhost:5050/api/auth/register-password \
  -H "Content-Type: application/json" \
  -d '{
    "username": "newuser",
    "password": "secure_password",
    "phone": "+919876543210",
    "email": "user@example.com",
    "name": "User Name"
  }'
```

---

## 🚀 Running Manabus App

### Backend
```bash
cd backend
npm install
npm run dev
# Server running on http://localhost:5050
```

### Frontend (Flutter Web)
```bash
cd frontend
flutter pub get
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8103
# Access at http://localhost:8103
```

### Admin Panel
```bash
cd admin-web
python3 -m http.server 9090
# Access at http://localhost:9090
```

---

## 📱 Mobile Deployment Notes

### Android Configuration
1. Add Google Services JSON to `android/app/google-services.json`
2. Update signing configuration in `android/app/build.gradle`
3. Test Google Sign-In with Firebase console

### iOS Configuration
1. Download GoogleServiceInfo.plist from Firebase
2. Add to Xcode project (ios/Runner/)
3. Configure URL schemes for OAuth callback

---

## 🔧 Troubleshooting

### Google Login Returns "Invalid Google token"
- Verify GOOGLE_CLIENT_ID in .env matches your Web OAuth credentials
- Check token expiry (tokens expire quickly)
- Ensure frontend is sending correct idToken

### Login Returns "Invalid credentials"
- Verify endpoint is `/auth/login-password` (not `/auth/login`)
- Check user exists in database with password hash
- Password hashing uses bcrypt with 10 rounds

### OTP Not Received
- Verify SMS_PROVIDER is configured (Twilio/MSG91/Fast2SMS)
- Check provider credentials in .env
- Test SMS provider separately

---

## 📝 API Endpoints Summary

| Method | Endpoint | Purpose | Body |
|--------|----------|---------|------|
| POST | `/auth/register-password` | Register with password | username, password, phone, email, name |
| POST | `/auth/login-password` | Login with password | identifier, password |
| POST | `/auth/google` | Google OAuth login | idToken |
| POST | `/auth/send-otp` | Request OTP | phoneNumber |
| POST | `/auth/verify-otp` | Verify OTP & login | phoneNumber, otp |
| GET | `/auth/me` | Get current user | (requires Bearer token) |

---

## ✨ Next Steps

1. ✅ Update app name to "manabus" - DONE
2. ✅ Create manabus logo - DONE
3. ✅ Fix login endpoint - DONE
4. 📋 Set up Google OAuth credentials
5. 📋 Configure .env with GOOGLE_CLIENT_ID
6. 📋 Test all authentication flows
7. 📋 Deploy to production

---

**Last Updated:** March 19, 2026  
**App Name:** manabus  
**Status:** Ready for Google OAuth Setup
