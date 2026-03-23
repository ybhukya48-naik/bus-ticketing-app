# 🚀 TSRTC Application Startup Guide

**Date:** March 19, 2026  
**Status:** Ready to Run  

---

## ⚙️ SYSTEM REQUIREMENTS CHECK

✅ **Node.js:** v24.11.0  
✅ **npm:** 11.6.1  
✅ **Python:** 3.11.9  
✅ **Git:** 2.52.0  
✅ **Backend Dependencies:** Installed (371 packages)  

---

## 📋 APPLICATION COMPONENTS

The TSRTC application has 3 main components:

### 1. **Backend API** (Express.js + Node.js)
- Port: 5050 (configured in .env)
- Requires: PostgreSQL database
- Features: REST API, Real-time tracking (Socket.IO), Authentication

### 2. **Frontend** (Flutter)
- Port: 8103 (web-server)
- Requires: Flutter SDK
- Features: Mobile app, cross-platform (iOS/Android/Web)

### 3. **Admin Web** (HTML/CSS/JavaScript)
- Port: 9090
- Requirements: None (static HTML)
- Features: Admin dashboard, operator panel, bus tracking

---

## 🛠️ SETUP INSTRUCTIONS

### **Backend Setup**

```bash
cd backend

# Environment is configured (copy from .env.example if needed)
# .env file created with default values

# Install dependencies (DONE ✓)
npm install

# Start the backend server
npm run dev
```

**Note:** The backend requires a **PostgreSQL database** with connection string set in `DATABASE_URL` environment variable.

**Default Configuration** (.env.example):
```
PORT=5050
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/bussapp
NODE_ENV=development
JWT_SECRET=replace_with_secure_secret
```

### **Admin Web Setup**

```bash
cd admin-web

# Start local HTTP server
python3 -m http.server 9090
```

**Access URLs:**
- Admin Panel: http://localhost:9090/index.html
- Operator Panel: http://localhost:9090/operator.html

### **Frontend Setup**

```bash
cd frontend

# Get Flutter dependencies
flutter pub get

# Run Flutter app
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8103
```

**Access URL:** http://0.0.0.0:8103

---

## 📖 QUICK START OPTIONS

### Option 1: Run Admin Web Only (No Database Required)
```bash
cd admin-web
python3 -m http.server 9090
# Visit http://localhost:9090/index.html
```

### Option 2: Run All Components (Requires PostgreSQL)

**Terminal 1 - Backend:**
```bash
cd backend
npm run dev
```

**Terminal 2 - Admin Web:**
```bash
cd admin-web
python3 -m http.server 9090
```

**Terminal 3 - Frontend:**
```bash
cd frontend
flutter run -d web-server
```

### Option 3: Custom Backend Port
Edit `.env` in backend directory:
```
PORT=5000  # Change to any available port
```

---

## 🗄️ DATABASE SETUP (PostgreSQL)

### Required for Backend to Function

**Install PostgreSQL:**
- Download from https://www.postgresql.org/download/
- Create database: `bussapp`
- Create user: `postgres` with password `postgres`

**Database Connection String:**
```
postgresql://postgres:postgres@localhost:5432/bussapp
```

**Run Migrations:**
```bash
cd backend
npm run migrate
```

---

## 📊 API ENDPOINTS

Once backend is running at `http://localhost:5050`:

### Health Check
```bash
curl http://localhost:5050/health
```

### Authentication
```bash
curl -X POST http://localhost:5050/api/auth/send-otp \
  -H "Content-Type: application/json" \
  -d '{"phone": "+919876543210"}'
```

### Search Buses
```bash
curl "http://localhost:5050/api/buses/search?source=Hyderabad&destination=Bengaluru&journeyDate=2026-03-20"
```

---

## 🎯 WHAT TO EXPECT

### Backend (Port 5050)
- ✅ Health check endpoint working
- ✅ API routes accessible
- ✅ WebSocket for real-time tracking
- ✅ Authentication endpoints ready
- ⚠️ Database operations require PostgreSQL

### Admin Web (Port 9090)
- ✅ Admin dashboard loads
- ✅ Operator panel accessible
- ✅ Real-time bus tracking visualization
- ✅ Dashboard statistics display

### Frontend (Port 8103)
- ✅ Flutter web app loads
- ✅ Navigation working
- ✅ API integration ready
- ✅ Maps and tracking features

---

## 🔍 TESTING WITHOUT DATABASE

### Test Admin Web (No database needed)
```bash
cd admin-web
python3 -m http.server 9090
# Open http://localhost:9090/index.html
```

### Test Backend Health Endpoint (with npm dev)
```bash
cd backend
npm run dev
# In another terminal:
# curl http://localhost:5050/health
```

---

## ⚠️ TROUBLESHOOTING

### Backend Won't Start
**Error:** `Database connection failed`  
**Solution:** 
- Install PostgreSQL
- Create database `bussapp`
- Update `DATABASE_URL` in `.env`
- Run `npm run migrate`

**Error:** `Port 5050 already in use`  
**Solution:**
- Edit `.env` and change PORT
- Or kill process: `netstat -ano | findstr :5050`

### Admin Web Won't Load
**Error:** `Port 9090 already in use`  
**Solution:**
```bash
python3 -m http.server 9091  # Change port
# Visit http://localhost:9091/index.html
```

### Frontend Flutter Issues
**Error:** `Flutter not found`  
**Solution:**
- Install Flutter SDK from https://flutter.dev/docs/get-started/install
- Add Flutter to PATH
- Run `flutter pub get` in frontend directory

---

## 📱 ACCESSING THE APPLICATIONS

| Component | URL | Port | Requires |
|-----------|-----|------|----------|
| Backend | http://localhost:5050 | 5050 | Node.js, PostgreSQL |
| Admin Web | http://localhost:9090 | 9090 | Python |
| Frontend | http://0.0.0.0:8103 | 8103 | Flutter |
| Health Check | http://localhost:5050/health | 5050 | Node.js |

---

## 🔐 DEFAULT CREDENTIALS

**Admin Account** (from .env.example):
```
Email: admin@bussapp.com
Password: Admin@123
```

**Test Phone Number:**
```
Phone: +919876543210
```

---

## 📚 FOR MORE INFORMATION

- **Backend:** See `backend/README.md`
- **Frontend:** See `frontend/README.md`
- **Admin Web:** See `admin-web/README.md`
- **API Docs:** See `docs/api_reference.md`
- **Architecture:** See `docs/architecture.md`

---

## ✨ NEXT STEPS

### To Start Backend:
```bash
cd backend
npm run dev
```

### To Start Admin Web:
```bash
cd admin-web
python3 -m http.server 9090
```

### To Start Frontend:
```bash
cd frontend
flutter run -d web-server
```

---

**Generated:** March 19, 2026  
**Application:** TSRTC Bus Booking Platform  
**Status:** Ready to Run ✅
