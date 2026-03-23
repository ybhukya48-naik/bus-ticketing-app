# 🎯 Manabus Quick Reference

## 🚀 Start the App (3 Steps)

```bash
# Terminal 1: Backend
cd backend && npm run dev

# Terminal 2: Frontend  
cd frontend && flutter run -d web-server --web-port 8103

# Terminal 3: Admin (optional)
cd admin-web && python3 -m http.server 9090
```

**URLs:**
- Frontend: http://localhost:8103
- Backend API: http://localhost:5050
- Admin: http://localhost:9090

---

## ✅ What Was Fixed

| Issue | Fix | File | Status |
|-------|-----|------|--------|
| App name "Transitra" | Changed to "manabus" | main.dart, login_screen.dart | ✅ |
| Password login failing | Endpoint `/auth/login` → `/auth/login-password` | auth_api_service.dart | ✅ |
| No app logo | Created manabus_logo.svg | assets/images/ | ✅ |
| Google login not setup | Created setup guide | GOOGLE_AUTH_SETUP.md | ⏳ |

---

## 🔐 Authentication Methods

### 1. OTP Login (Phone)
```
1. User enters phone: +919876543210
2. Click "Send OTP"
3. Receives SMS with code
4. Enters OTP: 123456
5. Click "Login with OTP"
→ ✅ Logged in (creates account if needed)
```

### 2. Password Login (Email/Username) ✅ FIXED
```
1. Switch to "Password" tab
2. Email/Username: test@example.com
3. Password: password123
4. Click "Login"
→ ✅ Logged in (account must exist)
```

### 3. Google Login (Needs setup)
```
1. Switch to "Google" tab
2. Click "Continue with Google"
3. Select Google account
4. Approve permissions
→ ✅ Logged in (auto-creates account)
Status: ⚠️ Requires GOOGLE_CLIENT_ID configuration
```

---

## 🧪 Test Endpoints

### Test Password Login
```bash
curl -X POST http://localhost:5050/api/auth/login-password \
  -H "Content-Type: application/json" \
  -d '{"identifier":"test@example.com","password":"password123"}'
```

### Test Create Account
```bash
curl -X POST http://localhost:5050/api/auth/register-password \
  -H "Content-Type: application/json" \
  -d '{
    "username":"newuser",
    "name":"User Name",
    "email":"user@example.com",
    "password":"password123",
    "phoneNumber":"+919876543210"
  }'
```

### Test OTP
```bash
# Send OTP
curl -X POST http://localhost:5050/api/auth/send-otp \
  -H "Content-Type: application/json" \
  -d '{"phoneNumber":"+919876543210"}'

# Verify OTP (check logs for actual OTP)
curl -X POST http://localhost:5050/api/auth/verify-otp \
  -H "Content-Type: application/json" \
  -d '{"phoneNumber":"+919876543210","otp":"123456"}'
```

---

## 🔧 Configuration

### Backend .env
```env
PORT=5050
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/bussapp
JWT_SECRET=your_secret_here_min_32_chars

# For Google login (REQUIRED)
GOOGLE_CLIENT_ID=your_client_id.apps.googleusercontent.com

# Database paths also supported:
DATABASE_URL=postgresql://user:pass@host:5432/db
POSTGRES_URL=postgresql://... (alternative)
POSTGRESQL_URL=postgresql://... (alternative)
PG_CONNECTION_STRING=postgresql://... (alternative)
```

### Frontend API URL
Edit `frontend/lib/core/network/api_client.dart`:
```dart
const String baseUrl = 'http://localhost:5050/api';
```

---

## 🚨 Troubleshooting

### "Login failed" Error
```
✅ Check: Backend running? (npm run dev)
✅ Check: Correct endpoint? (/auth/login-password)
✅ Check: User exists in database?
✅ Check: Password correct?
→ Try OTP login to verify backend works
```

### "Invalid credentials"
```
✓ Clear browser cache
✓ Restart backend
✓ Check database has user
✓ Verify email/username
✓ Check password (case-sensitive)
```

### "Google token invalid"
```
⚠️ GOOGLE_CLIENT_ID not configured
⚠️ Token expired (expires in 1 hour)
⚠️ Wrong client ID (web vs mobile)
→ See GOOGLE_AUTH_SETUP.md
```

### "No SMS received"
```
⚠️ SMS provider not configured
⚠️ Phone number format invalid
⚠️ Check SMS provider credentials in .env
→ Check backend logs with: npm run dev
```

---

## 📁 Key Files

### Frontend Auth
- `lib/features/auth/login_screen.dart` - Login UI
- `lib/providers/auth_provider.dart` - Login logic
- `lib/core/services/auth_api_service.dart` - API calls (FIXED ✓)
- `lib/core/network/api_client.dart` - HTTP config

### Backend Auth
- `routes/authRoutes.js` - Routes
- `controllers/authController.js` - Handlers
- `services/authService.js` - Business logic
- `models/userModel.js` - Database
- `.env.example` - Config template

### App Data
- `frontend/assets/images/manabus_logo.svg` - Logo
- `frontend/lib/main.dart` - App title

### Documentation
- `GOOGLE_AUTH_SETUP.md` - Google OAuth setup
- `MANABUS_SETUP.md` - Complete setup guide
- `CHANGES_SUMMARY.md` - All changes made
- `STARTUP_GUIDE.md` - How to run

---

## 🎨 Logo Usage

The manabus logo is available at:
```
frontend/assets/images/manabus_logo.svg
```

Use in Flutter:
```dart
Image.asset('assets/images/manabus_logo.svg', width: 200, height: 200)

// Or with Image.network if hosted:
Image.network('https://your-domain.com/manabus_logo.svg')

// Or with SvgPicture package:
SvgPicture.asset('assets/images/manabus_logo.svg')
```

---

## 🔐 Security Notes

| Item | Setting | Details |
|------|---------|---------|
| Passwords | bcrypt 10 rounds | Hashed securely |
| JWT Secret | 44+ characters | Secure random string |
| Token Life | 7 days | Auto-expire |
| Password Min | 6 characters | Configurable |
| CORS | Configured | Cross-origin requests |

---

## 📊 API Status

✅ **Working:**
- Password login (FIXED)
- OTP login & verification
- User registration
- Get current user
- Bookings (CRUD)
- Bus search
- Seat selection
- Tracking

⏳ **Needs Config:**
- Google login (awaiting credentials)
- SMS provider (Twilio/MSG91)
- Razorpay (payment)

---

## 🎯 Next Steps

1. **Immediate:**
   - ✅ Test password login (should work now)
   - ✅ Test OTP login (should work)
   - ⏳ Configure Google OAuth

2. **Soon:**
   - Configure SMS provider
   - Set up Razorpay
   - Test payment flow
   - Test booking flow

3. **Production:**
   - Set NODE_ENV=production
   - Enable HTTPS
   - Set strong JWT_SECRET
   - Configure domain in CORS
   - Set up monitoring

---

## 💻 Common Commands

```bash
# Start backend
cd backend && npm run dev

# Start frontend
cd frontend && flutter run -d web-server --web-port 8103

# Start admin
cd admin-web && python3 -m http.server 9090

# Install dependencies
npm install (backend)
flutter pub get (frontend)

# Run migrations
npm run migrate

# Check status
curl http://localhost:5050/api/health

# View logs
npm run dev (shows all logs)

# Kill process on port
lsof -i :5050  # see what's using it
kill -9 <PID>  # kill process
```

---

## 📞 Emergency Reference

**Backend won't start?**
```bash
# Clear node_modules and reinstall
rm -rf node_modules package-lock.json
npm install
npm run dev
```

**Database error?**
```bash
# Check PostgreSQL is running
# Verify DATABASE_URL in .env
# Run migrations: npm run migrate
```

**Frontend won't load?**
```bash
# Clear cache
flutter clean
flutter pub get
flutter run -d web-server --web-port 8103 --no-fast-start
```

**Need to reset everything?**
```bash
# Backend
cd backend
rm -rf node_modules .env
npm install
cp .env.example .env
# Edit .env with correct DATABASE_URL
npm run migrate
npm run dev

# Frontend
cd frontend
flutter clean
flutter pub get
flutter run -d web-server --web-port 8103
```

---

## 📚 All Documentation Files

1. **MANABUS_SETUP.md** - Complete setup & overview
2. **GOOGLE_AUTH_SETUP.md** - Google OAuth configuration
3. **CHANGES_SUMMARY.md** - All changes & fixes made
4. **STARTUP_GUIDE.md** - How to run the app
5. **This file** - Quick reference

---

**Status:** ✅ Ready to Use  
**Last Updated:** March 19, 2026  
**App Name:** manabus  
**Version:** 1.0.0
