# 🚀 Manabus App - Complete Setup & Fixes

## 📋 Overview
Manabus is a modern bus ticket booking application with features like:
- Real-time bus tracking
- Multiple authentication methods (OTP, Password, Google)
- Seat selection and booking management
- Wallet and payment integration
- Admin and operator dashboards

---

## ✅ Recently Fixed Issues

### 1. **App Branding** ✓
- App name changed to **"manabus"** (was "Transitra")
- Logo created: `frontend/assets/images/manabus_logo.svg`
- Updated in:
  - `frontend/lib/main.dart` - App title
  - `frontend/lib/features/auth/login_screen.dart` - Login screen

### 2. **User Login Issue** ✓
**Problem:** Password login was failing
**Root Cause:** Frontend was calling wrong endpoint `/auth/login` instead of `/auth/login-password`
**Solution:** Updated `frontend/lib/core/services/auth_api_service.dart`
```dart
// BEFORE (Wrong endpoint)
await ApiClient.dio.post('/auth/login', data: {...})

// AFTER (Fixed endpoint)
await ApiClient.dio.post('/auth/login-password', data: {...})
```

### 3. **Google Account Login** ⚠️
**Status:** Needs configuration
**Required Actions:**
1. Create Google OAuth 2.0 credentials in Google Cloud Console
2. Add GOOGLE_CLIENT_ID to `backend/.env`
3. Configure Android/iOS OAuth settings in Flutter app
See `GOOGLE_AUTH_SETUP.md` for detailed instructions

---

## 🔧 Quick Setup

### Prerequisites
```
✓ Node.js v24.11.0+
✓ PostgreSQL database
✓ Flutter SDK 3.3+
✓ Python 3.11+ (for admin panel)
```

### Backend Setup
```bash
# 1. Navigate to backend
cd backend

# 2. Copy environment template
cp .env.example .env

# 3. Configure .env (required)
# - DATABASE_URL: your PostgreSQL connection
# - JWT_SECRET: secure random string (min 32 chars)
# - GOOGLE_CLIENT_ID: from Google Cloud Console (required for Google login)

# 4. Install dependencies
npm install

# 5. Run migrations (first time)
npm run migrate

# 6. Start server
npm run dev
# Server: http://localhost:5050
```

### Frontend Setup
```bash
# 1. Navigate to frontend
cd frontend

# 2. Get dependencies
flutter pub get

# 3. Run on web
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8103
# Access: http://localhost:8103

# For Android/iOS, see GOOGLE_AUTH_SETUP.md for OAuth configuration
```

### Admin Panel Setup
```bash
# 1. Navigate to admin web
cd admin-web

# 2. Start HTTP server
python3 -m http.server 9090

# Access: http://localhost:9090
# - Admin: http://localhost:9090/index.html
# - Operator: http://localhost:9090/operator.html
```

---

## 🔐 Authentication Methods

### 1. OTP-Based Login (Phone)
```
Send OTP → Verify OTP → Auto-login
Endpoints: /auth/send-otp, /auth/verify-otp
```

### 2. Password Login
```
Email/Username + Password → Login
Endpoint: /auth/login-password
Status: ✅ FIXED - Was calling wrong endpoint
```

### 3. Google OAuth
```
Google Account → Google Sign-In → Login
Endpoint: /auth/google
Status: ⚠️ Requires GOOGLE_CLIENT_ID configuration
```

---

## 📁 Project Structure

```
TSRTC/
├── backend/                    # Node.js Express API
│   ├── config/                 # Database, Firebase config
│   ├── controllers/            # Request handlers
│   ├── models/                 # Database models
│   ├── routes/                 # API routes
│   ├── services/               # Business logic
│   ├── middlewares/            # Auth, error handling
│   ├── migrations/             # SQL migrations
│   └── .env                    # Environment variables
│
├── frontend/                   # Flutter app
│   ├── lib/
│   │   ├── features/          # App screens
│   │   ├── providers/         # State management
│   │   ├── services/          # API services
│   │   ├── core/              # Constants, theme
│   │   └── main.dart          # Entry point
│   ├── assets/                # Images, icons
│   │   └── images/
│   │       └── manabus_logo.svg  # 🆕 App logo
│   └── pubspec.yaml           # Dependencies
│
├── admin-web/                 # Admin dashboard
│   ├── index.html             # Admin panel
│   ├── operator.html          # Operator panel
│   ├── app.js                 # Frontend logic
│   └── styles.css             # Styling
│
├── docs/                      # Documentation
├── GOOGLE_AUTH_SETUP.md       # 🆕 Google OAuth guide
└── STARTUP_GUIDE.md           # How to run the app
```

---

## 🔗 API Endpoints

### Authentication
| Method | Endpoint | Purpose |
|--------|----------|---------|
| POST | `/api/auth/register-password` | Register new user |
| POST | `/api/auth/login-password` | Login with credentials |
| POST | `/api/auth/google` | Google OAuth login |
| POST | `/api/auth/send-otp` | Request OTP |
| POST | `/api/auth/verify-otp` | Verify OTP |
| GET | `/api/auth/me` | Get current user |

### Bookings
| Method | Endpoint | Purpose |
|--------|----------|---------|
| GET | `/api/bookings` | List user bookings |
| POST | `/api/bookings` | Create new booking |
| GET | `/api/bookings/:id` | Get booking details |
| PUT | `/api/bookings/:id` | Update booking |
| DELETE | `/api/bookings/:id` | Cancel booking |

### Buses
| Method | Endpoint | Purpose |
|--------|----------|---------|
| GET | `/api/buses` | Search available buses |
| GET | `/api/buses/:id` | Get bus details |
| GET | `/api/buses/:id/seats` | Get seat availability |

### Tracking
| Method | Endpoint | Purpose |
|--------|----------|---------|
| GET | `/api/tracking/:bookingId` | Real-time bus tracking |

See API documentation in `docs/api_reference.md` for complete list.

---

## 🧪 Testing Authentication

### Test Password Login (Fixed ✓)
```bash
# Endpoint: POST /api/auth/login-password
curl -X POST http://localhost:5050/api/auth/login-password \
  -H "Content-Type: application/json" \
  -d '{
    "identifier": "test@example.com",
    "password": "password123"
  }'

# Expected: 200 OK with JWT token
```

### Test Google Login (Requires config)
```bash
# Get idToken from frontend Google Sign-In
# Endpoint: POST /api/auth/google
curl -X POST http://localhost:5050/api/auth/google \
  -H "Content-Type: application/json" \
  -d '{
    "idToken": "GOOGLE_ID_TOKEN_HERE"
  }'

# Expected: 200 OK with JWT token
```

### Test OTP Login
```bash
# Step 1: Request OTP
curl -X POST http://localhost:5050/api/auth/send-otp \
  -H "Content-Type: application/json" \
  -d '{"phoneNumber": "+919876543210"}'

# Step 2: Verify OTP
curl -X POST http://localhost:5050/api/auth/verify-otp \
  -H "Content-Type: application/json" \
  -d '{"phoneNumber": "+919876543210", "otp": "123456"}'
```

---

## 🚨 Troubleshooting

### Issue: "Invalid credentials" on password login
**Status:** Should be FIXED ✓
**Check:**
1. Endpoint is `/auth/login-password` (not `/auth/login`)
2. User exists with email/username and password hash
3. Password is correct (case-sensitive)

### Issue: Google login fails with "Invalid Google token"
**Status:** Requires Google OAuth setup
**Fix:**
1. Set GOOGLE_CLIENT_ID in `backend/.env`
2. Verify it matches Google Cloud Console
3. Check token expiry (tokens expire in 1 hour)

### Issue: OTP not received
**Check:**
1. SMS provider configured (Twilio/MSG91/Fast2SMS)
2. Provider credentials in `.env`
3. Phone number format is correct

### Issue: Database connection error
**Fix:**
1. PostgreSQL running and accessible
2. DATABASE_URL in `.env` is correct format
3. Database exists and migrations applied

---

## 📝 Environment Variables Template

Create `backend/.env` based on `.env.example`:

```env
# Server
PORT=5050
NODE_ENV=development
PUBLIC_APP_URL=http://localhost:8095

# Database
DATABASE_URL=postgresql://postgres:password@localhost:5432/bussapp

# Security
JWT_SECRET=your_secure_secret_key_min_32_characters_long

# Google OAuth (REQUIRED for Google login)
GOOGLE_CLIENT_ID=your_google_client_id_from_gcp.apps.googleusercontent.com

# SMS Provider (for OTP)
SMS_PROVIDER=twilio
TWILIO_ACCOUNT_SID=your_twilio_account_sid
TWILIO_AUTH_TOKEN=your_twilio_token
TWILIO_PHONE_NUMBER=+1234567890

# Payment
RAZORPAY_KEY_ID=your_razorpay_key
RAZORPAY_KEY_SECRET=your_razorpay_secret

# Admin
ADMIN_EMAIL=admin@manabus.com
ADMIN_PASSWORD=SecurePassword123
```

---

## 🎯 Next Steps

- [ ] Set up Google OAuth (see GOOGLE_AUTH_SETUP.md)
- [ ] Configure SMS provider for OTP
- [ ] Test all authentication methods
- [ ] Set up payment gateway (Razorpay)
- [ ] Deploy to production
- [ ] Monitor error logs and user feedback

---

## 📚 Documentation

- **API Reference:** `docs/api_reference.md`
- **Architecture:** `docs/architecture.md`
- **Google Auth:** `GOOGLE_AUTH_SETUP.md`
- **Startup Guide:** `STARTUP_GUIDE.md`

---

## 💬 Support

For issues or questions:
1. Check the relevant documentation file
2. Review error logs in console
3. Verify environment variables are set correctly
4. Test endpoints using curl or Postman

---

**App Name:** Manabus  
**Last Updated:** March 19, 2026  
**Status:** ✅ Password login fixed, Google OAuth needs setup
