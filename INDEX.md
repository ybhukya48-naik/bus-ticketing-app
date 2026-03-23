# 📚 TSRTC Extraction - Quick Reference Index

**Extracted:** March 19, 2026  
**Repository:** https://github.com/Sahithya-Gandhe/TSRTC.git  
**Location:** `c:\Users\Yakub\OneDrive\Documents\Desktop\bus app\TSRTC`  

---

## 🎯 START HERE

### 1️⃣ For Quick Overview
📄 **[EXTRACTION_SUMMARY.md](EXTRACTION_SUMMARY.md)**
- Project overview
- What's been extracted
- Next steps to run locally
- Quick statistics

### 2️⃣ For Complete Code
📄 **[COMPLETE_CODE_EXTRACTION.md](COMPLETE_CODE_EXTRACTION.md)**
- Full project structure
- Technology stack
- All 270 files catalogued
- Feature overview
- Setup instructions

### 3️⃣ For Source Code
📄 **[SOURCE_CODE_REFERENCE.md](SOURCE_CODE_REFERENCE.md)**
- Complete code snippets
- Backend implementation details
- Frontend setup (Flutter)
- Admin web code
- Database configuration
- Authentication service
- Socket.IO tracking

### 4️⃣ For API & Database
📄 **[API_DATABASE_DOCS.md](API_DATABASE_DOCS.md)**
- All API endpoints with examples
- Complete database schema
- Request/response formats
- Architecture diagrams
- Business flows
- Security measures
- Deployment info

---

## 📁 MAIN DIRECTORIES

### `admin-web/` - Admin Dashboard
```
5 files: HTML, CSS, JavaScript
- Admin panel interface
- Operator dashboard
- Real-time tracking visualization
- Bus management UI
```

### `backend/` - Express.js API
```
73 files total:
- 13 Controllers (authController, bookingController, etc.)
- 5 Models (User, Booking, Bus, OTP, Wallet)
- 14 Routes (auth, buses, bookings, payments, etc.)
- 17 Services (Auth, Booking, Payment, Tracking, etc.)
- 11 SQL Migrations
- 2 Middlewares (Auth, Error)
- Socket.IO configuration
- Database setup
```

### `frontend/` - Flutter Mobile App
```
184 files total:
- Dart source code
- Android native configuration
- iOS native configuration
- Assets and images
- Firebase configuration
```

### `docs/` - Project Documentation
```
2 files:
- api_reference.md - API endpoints
- architecture.md - System architecture
```

---

## 🔑 KEY FILES TO UNDERSTAND

### Backend Flow
1. **Entry Point:** `backend/server.js`
2. **App Setup:** `backend/src/app.js`
3. **Routes:** `backend/routes/index.js`
4. **Example Controller:** `backend/controllers/authController.js`
5. **Example Service:** `backend/services/authService.js`
6. **Database:** `backend/config/db.js`
7. **Migrations:** `backend/migrations/001_init.sql`

### Frontend Flow
1. **Dependencies:** `frontend/pubspec.yaml`
2. **Project Structure:** `frontend/lib/` (Dart code)
3. **Android Config:** `frontend/android/`
4. **iOS Config:** `frontend/ios/`

### Admin Interface
1. **Dashboard:** `admin-web/index.html`
2. **Operator Panel:** `admin-web/operator.html`
3. **Logic:** `admin-web/app.js`
4. **Styling:** `admin-web/styles.css`

---

## 🚀 GETTING STARTED

### Run Backend
```bash
cd backend
cp .env.example .env
# Edit .env with your settings
npm install
npm run migrate
npm run dev
```

### Run Frontend
```bash
cd frontend
flutter pub get
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8103
```

### Run Admin Web
```bash
cd admin-web
python3 -m http.server 9090
# Visit http://localhost:9090/index.html
```

---

## 📊 QUICK STATS

| Component | Count | Type |
|-----------|-------|------|
| **Total Files** | 270+ | All |
| **Backend Files** | 73 | JavaScript |
| **Frontend Files** | 184 | Dart |
| **Admin Web Files** | 5 | HTML/CSS/JS |
| **SQL Migrations** | 11 | SQL |
| **API Endpoints** | 50+ | REST |
| **Database Tables** | 11 | PostgreSQL |
| **Documentation** | 81.2 KB | Markdown |

---

## 💻 TECHNOLOGY STACK

### Frontend
- Flutter 3.22+
- Dart
- Provider (State Management)
- GoRouter (Navigation)
- Dio (HTTP)
- Google Maps

### Backend
- Node.js 18+
- Express.js
- PostgreSQL 14+
- JWT Authentication
- Socket.IO (Real-time)
- Razorpay (Payments)

### Infrastructure
- Twilio (SMS)
- Firebase (Push Notifications)
- Google Auth (OAuth)
- Docker (Deployment Ready)

---

## 🔐 Key Features

✅ Multi-provider Authentication (Phone, Email, Google)  
✅ Real-time Bus Tracking (Socket.IO)  
✅ Razorpay Payment Integration  
✅ Wallet System  
✅ Parcel Tracking  
✅ Admin Dashboard  
✅ Operator Console  
✅ Push Notifications  
✅ SMS Alerts  
✅ Dynamic Pricing  

---

## 📞 Important Documentation

| Document | Purpose |
|----------|---------|
| README.md | Main project info |
| backend/README.md | Backend setup |
| frontend/README.md | Frontend setup |
| admin-web/README.md | Admin web setup |
| docs/api_reference.md | API endpoints |
| docs/architecture.md | System design |
| LICENSE | MIT License |
| .env.example | Environment vars template |
| render.yaml | Deployment config |

---

## 🎓 Learning Path

1. **Start:** EXTRACTION_SUMMARY.md
2. **Structure:** COMPLETE_CODE_EXTRACTION.md
3. **Code:** SOURCE_CODE_REFERENCE.md
4. **Integration:** API_DATABASE_DOCS.md
5. **Details:** Check individual README files

---

## ✨ What You Have

✅ **Complete Source Code** - All 270+ files  
✅ **Documentation** - 80+ KB comprehensive guides  
✅ **API Reference** - All endpoints with examples  
✅ **Database Schema** - Complete DDL  
✅ **Code Snippets** - Key implementations  
✅ **Setup Guides** - For all components  
✅ **Architecture** - System design diagrams  
✅ **Examples** - Request/response formats  

---

## 🛠️ Configuration Needed

Before running locally, you'll need:

**Environment Variables (.env):**
- DATABASE_URL - PostgreSQL connection
- PORT - Server port
- JWT_SECRET - Token signing key
- TWILIO credentials - SMS gateway
- RAZORPAY keys - Payment processing
- GOOGLE credentials - Authentication
- FIREBASE config - Push notifications

See `backend/.env.example` for template.

---

## 🌐 External Resources

- **GitHub Repository:** https://github.com/Sahithya-Gandhe/TSRTC.git
- **Flutter Documentation:** https://flutter.dev/docs
- **Express.js Documentation:** https://expressjs.com/
- **PostgreSQL Documentation:** https://www.postgresql.org/docs/
- **Razorpay API:** https://razorpay.com/docs/api/
- **Socket.IO Guide:** https://socket.io/docs/

---

## 📝 Notes

- All source code is documented with comments
- Database migrations are sequential and idempotent
- API follows REST conventions
- Authentication uses JWT with 7-day expiration
- Real-time features use WebSocket via Socket.IO
- Payments are secured via Razorpay webhooks

---

**Generated:** March 19, 2026  
**Repository:** https://github.com/Sahithya-Gandhe/TSRTC.git  
**Status:** ✅ Complete Extraction with Full Documentation

---

## 🎯 Next Action

Open **EXTRACTION_SUMMARY.md** for detailed instructions on how to run the application locally!
