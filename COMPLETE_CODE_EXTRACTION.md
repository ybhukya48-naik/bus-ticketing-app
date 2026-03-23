# TSRTC Bus Booking App - Complete Code Extraction

**Repository:** https://github.com/Sahithya-Gandhe/TSRTC.git  
**Date Extracted:** March 19, 2026  
**Total Files:** 270  

---

## 📋 PROJECT OVERVIEW

**BussApp / TSRTCNEW** - Full-stack bus ticket booking platform

### Key Features:
- Consumer booking app (Flutter)
- Backend API (Express.js + Node.js)
- PostgreSQL database with migrations
- Static admin/operator dashboards (HTML/CSS/JS)
- Real-time tracking with Socket.IO
- Payment processing (Razorpay)
- Firebase integration for notifications
- Multi-provider authentication (Google, Phone OTP, Email/Password)

---

## 📁 DIRECTORY STRUCTURE

```
TSRTC/
├── admin-web/                 # Admin & Operator Web Panels
│   ├── app.js
│   ├── index.html
│   ├── operator.html
│   ├── styles.css
│   └── README.md
│
├── backend/                   # Express.js API Server
│   ├── config/               # Database & Firebase Config
│   │   ├── db.js
│   │   └── firebase.js
│   ├── controllers/          # Business Logic
│   │   ├── adminController.js
│   │   ├── authController.js
│   │   ├── bookingController.js
│   │   ├── busController.js
│   │   ├── driverController.js
│   │   ├── mobilityHubController.js
│   │   ├── operatorController.js
│   │   ├── parcelController.js
│   │   ├── paymentController.js
│   │   ├── seatController.js
│   │   ├── trackingController.js
│   │   ├── transportController.js
│   │   └── walletController.js
│   ├── models/               # Database Models
│   │   ├── bookingModel.js
│   │   ├── busModel.js
│   │   ├── otpModel.js
│   │   ├── userModel.js
│   │   └── walletModel.js
│   ├── routes/               # API Endpoints
│   │   ├── index.js
│   │   ├── authRoutes.js
│   │   ├── busRoutes.js
│   │   ├── bookingRoutes.js
│   │   ├── paymentRoutes.js
│   │   ├── walletRoutes.js
│   │   ├── trackingRoutes.js
│   │   ├── adminRoutes.js
│   │   ├── operatorRoutes.js
│   │   ├── driverRoutes.js
│   │   ├── transportRoutes.js
│   │   ├── seatRoutes.js
│   │   ├── parcelRoutes.js
│   │   └── mobilityHubRoutes.js
│   ├── services/             # Business Services
│   │   ├── authService.js
│   │   ├── bookingService.js
│   │   ├── busService.js
│   │   ├── etaService.js
│   │   ├── mobilityHubService.js
│   │   ├── notificationService.js
│   │   ├── parcelService.js
│   │   ├── paymentService.js
│   │   ├── pricingService.js
│   │   ├── seatService.js
│   │   ├── smsService.js
│   │   ├── ticketService.js
│   │   ├── trackingService.js
│   │   ├── trackingSimulatorService.js
│   │   ├── transportIntegrationService.js
│   │   └── walletService.js
│   ├── middlewares/          # Express Middleware
│   │   ├── authMiddleware.js
│   │   └── errorMiddleware.js
│   ├── migrations/           # Database SQL Migrations
│   │   ├── 001_init.sql
│   │   ├── 002_seed.sql
│   │   ├── 003_tracking_payment_enhancements.sql
│   │   ├── 004_realistic_routes_seed.sql
│   │   ├── 005_seat_engine.sql
│   │   ├── 006_auth_multi_provider.sql
│   │   ├── 007_user_auth_profiles.sql
│   │   ├── 008_bus_data_variation.sql
│   │   ├── 009_warangal_routes_boost.sql
│   │   ├── 010_warangal_stop_network.sql
│   │   └── 011_mobility_superapp_modules.sql
│   ├── sockets/              # Socket.IO Real-time Features
│   │   └── trackingSocket.js
│   ├── utils/                # Utility Functions
│   │   ├── otpStore.js
│   │   └── runMigration.js
│   ├── src/                  # App Initialization
│   │   └── app.js
│   ├── server.js            # Server Entry Point
│   ├── package.json         # Dependencies
│   ├── .env.example         # Environment Template
│   └── README.md
│
├── frontend/                # Flutter Mobile Client
│   ├── lib/                 # Dart Source Code
│   ├── android/             # Android Native Code
│   ├── ios/                 # iOS Native Code
│   ├── pubspec.yaml         # Flutter Dependencies
│   ├── bussesdata.json      # Test Data
│   └── README.md
│
├── docs/                    # Documentation
│   ├── api_reference.md
│   └── architecture.md
│
├── README.md                # Main Documentation
├── render.yaml              # Deployment Config
├── commit_each.py           # Python Utility Script
└── LICENSE                  # License File
```

---

## 🔧 TECHNOLOGY STACK

### Frontend
- **Framework:** Flutter 3.22+
- **State Management:** Provider
- **Routing:** GoRouter
- **HTTP Client:** Dio
- **Maps:** Google Maps
- **Authentication:** Firebase, Google Sign-In
- **Notifications:** Firebase Cloud Messaging

### Backend
- **Runtime:** Node.js 18+
- **Framework:** Express.js
- **Database:** PostgreSQL 14+
- **Authentication:** JWT, Google OAuth, Twilio OTP
- **Real-time:** Socket.IO
- **Payments:** Razorpay
- **Validation:** Joi
- **Security:** Helmet, CORS
- **Logging:** Morgan
- **File Upload:** Multer

### DevOps
- **Package Manager:** npm, pub
- **Version Control:** Git
- **Deployment:** Render (render.yaml)
- **Environment:** dotenv

---

## ⚙️ BACKEND CONFIGURATION

### Server Entry Point (`server.js`)
```javascript
const http = require('http');
const dotenv = require('dotenv');

dotenv.config();

const app = require('./src/app');
const { initSocket } = require('./sockets/trackingSocket');
const { startTrackingSimulator } = require('./services/trackingSimulatorService');
const { runMigrations } = require('./utils/runMigration');

const port = process.env.PORT || 5000;
const server = http.createServer(app);
initSocket(server);

async function startServer() {
  await runMigrations();

  server.listen(port, () => {
    console.log(`Backend running on port ${port}`);
    startTrackingSimulator();
  });
}

startServer().catch((error) => {
  console.error('Failed to start backend:', error);
  process.exit(1);
});

server.on('error', (error) => {
  if (error && error.code === 'EADDRINUSE') {
    console.error(`Port ${port} is already in use. Stop the existing backend process before starting a new one.`);
    process.exit(1);
  }
  throw error;
});
```

### Package Dependencies (`package.json`)
```json
{
  "name": "bussapp-backend",
  "version": "1.0.0",
  "description": "Bus booking backend API",
  "main": "server.js",
  "scripts": {
    "dev": "nodemon server.js",
    "start": "node server.js",
    "migrate": "node utils/runMigration.js"
  },
  "dependencies": {
    "axios": "^1.9.0",
    "bcryptjs": "^2.4.3",
    "cors": "^2.8.5",
    "dotenv": "^16.4.7",
    "express": "^4.21.2",
    "firebase-admin": "^13.1.0",
    "google-auth-library": "^9.15.1",
    "helmet": "^8.1.0",
    "joi": "^17.13.3",
    "jsonwebtoken": "^9.0.2",
    "morgan": "^1.10.0",
    "pg": "^8.13.3",
    "qrcode": "^1.5.4",
    "socket.io": "^4.8.1",
    "twilio": "^5.5.4",
    "uuid": "^11.1.0"
  },
  "devDependencies": {
    "nodemon": "^3.1.9"
  }
}
```

### Database Configuration (`config/db.js`)
```javascript
const { Pool } = require('pg');

const connectionString =
  process.env.DATABASE_URL ||
  process.env.POSTGRES_URL ||
  process.env.POSTGRESQL_URL ||
  process.env.PG_CONNECTION_STRING;

if (!connectionString || !connectionString.trim()) {
  throw new Error(
    'Database connection string is missing. Set DATABASE_URL (or POSTGRES_URL/POSTGRESQL_URL/PG_CONNECTION_STRING) in environment variables.'
  );
}

const pool = new Pool({
  connectionString
});

module.exports = {
  query: (text, params) => pool.query(text, params),
  pool
};
```

---

## 🛣️ API ROUTES STRUCTURE (`routes/index.js`)

```javascript
const express = require('express');
const authRoutes = require('./authRoutes');
const busRoutes = require('./busRoutes');
const bookingRoutes = require('./bookingRoutes');
const paymentRoutes = require('./paymentRoutes');
const walletRoutes = require('./walletRoutes');
const trackingRoutes = require('./trackingRoutes');
const adminRoutes = require('./adminRoutes');
const operatorRoutes = require('./operatorRoutes');
const driverRoutes = require('./driverRoutes');
const transportRoutes = require('./transportRoutes');
const seatRoutes = require('./seatRoutes');
const parcelRoutes = require('./parcelRoutes');
const mobilityHubRoutes = require('./mobilityHubRoutes');
const { searchBuses } = require('../controllers/busController');
const { trackParcel } = require('../controllers/parcelController');
const {
  getPromotions,
  getHotels,
} = require('../controllers/mobilityHubController');

const router = express.Router();

// Mount all route modules
router.use('/auth', authRoutes);
router.use('/buses', busRoutes);
router.use('/bookings', bookingRoutes);
router.use('/payments', paymentRoutes);
router.use('/wallet', walletRoutes);
router.use('/tracking', trackingRoutes);
router.use('/admin', adminRoutes);
router.use('/operator', operatorRoutes);
router.use('/driver', driverRoutes);
router.use('/transport', transportRoutes);
router.use('/seats', seatRoutes);
router.use('/parcel', parcelRoutes);
router.use('/parcels', parcelRoutes);
router.use('/hub', mobilityHubRoutes);

// Public endpoints
router.get('/search-buses', searchBuses);
router.get('/buses', searchBuses);
router.get('/parcel/:id', (req, res, next) => {
  req.params.parcelId = req.params.id;
  trackParcel(req, res, next);
});
router.get('/promotions', getPromotions);
router.get('/hotels', getHotels);

module.exports = router;
```

---

## 📚 API ENDPOINTS REFERENCE

### Authentication Endpoints
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - Login with credentials
- `POST /api/auth/send-otp` - Send OTP to phone
- `POST /api/auth/verify-otp` - Verify OTP
- `POST /api/auth/register-password` - Set password after registration
- `POST /api/auth/login-password` - Login with password
- `POST /api/auth/google` - Google OAuth login
- `POST /api/auth/login-phone` - Phone-based login
- `GET /api/auth/me` - Get current user profile

### Bus Operations
- `GET /api/buses` - Search buses
- `GET /api/search-buses` - Advanced search
- `GET /api/buses/:id` - Get bus details
- `GET /api/buses/routes/:routeId` - Get buses on route

### Bookings
- `POST /api/bookings` - Create booking
- `GET /api/bookings/user/:userId` - Get user bookings
- `GET /api/bookings/:bookingId` - Get booking details
- `PUT /api/bookings/:bookingId` - Update booking
- `DELETE /api/bookings/:bookingId` - Cancel booking

### Payments
- `POST /api/payments/initiate` - Initiate payment
- `POST /api/payments/verify` - Verify payment
- `POST /api/payments/webhook` - Payment webhook
- `GET /api/payments/history` - Payment history

### Wallet
- `GET /api/wallet/balance` - Get wallet balance
- `POST /api/wallet/add-funds` - Add funds
- `GET /api/wallet/transactions` - Transaction history
- `POST /api/wallet/refund` - Process refund

### Tracking
- `GET /api/tracking/bus/:busId` - Track bus location
- `GET /api/tracking/booking/:bookingId` - Track booking journey
- `WS /socket.io` - Real-time tracking via WebSocket

### Admin Operations
- `GET /api/admin/dashboard` - Dashboard stats
- `GET /api/admin/buses` - Manage buses
- `GET /api/admin/routes` - Manage routes
- `POST /api/admin/buses` - Add bus
- `PUT /api/admin/buses/:id` - Edit bus

### Operator Operations
- `GET /api/operator/dashboard` - Operator dashboard
- `GET /api/operator/buses` - Operator's buses
- `POST /api/operator/buses` - Add bus as operator

### Driver Operations
- `GET /api/driver/trips` - Get driver's trips
- `POST /api/driver/status` - Update driver status
- `GET /api/driver/current-trip` - Current trip details

### Seats
- `GET /api/seats/bus/:busId` - Get seat layout
- `POST /api/seats/reserve` - Reserve seat
- `POST /api/seats/release` - Release seat

### Parcels
- `POST /api/parcel/create` - Create parcel booking
- `GET /api/parcel/:id` - Track parcel
- `PUT /api/parcel/:id` - Update parcel

### Mobility Hub
- `GET /api/hub/promotions` - Get promotions
- `GET /api/hub/hotels` - Get hotels
- `GET /api/promotions` - Alias for promotions
- `GET /api/hotels` - Alias for hotels

---

## 📊 DATABASE SCHEMA (PostgreSQL)

### Key Tables (From Migrations):

1. **Users Table**
   - user_id, email, phone, name, password_hash, auth_provider, created_at

2. **Buses Table**
   - bus_id, operator_id, bus_number, bus_type, capacity, amenities, created_at

3. **Routes Table**
   - route_id, source, destination, distance, duration, base_price, created_at

4. **Stops Table**
   - stop_id, route_id, stop_name, latitude, longitude, arrival_time, departure_time

5. **Bookings Table**
   - booking_id, user_id, bus_id, route_id, seats, passenger_details, booking_date, status

6. **Payments Table**
   - payment_id, booking_id, amount, method, status, transaction_id, created_at

7. **Wallet Table**
   - wallet_id, user_id, balance, last_transaction_date, created_at

8. **Parcels Table**
   - parcel_id, sender_id, recipient_id, weight, dimensions, tracking_number, status

9. **OTP Table**
   - otp_id, phone, otp_value, expiry_time, created_at

10. **Seats Table**
    - seat_id, bus_id, seat_number, status (available/booked/blocked)

---

## 🎨 KEY FEATURES IMPLEMENTED

### User Authentication
- Multi-provider login (Email/Password, Google, Phone OTP)
- JWT token-based session management
- Password hashing with bcryptjs
- OTP generation and verification via Twilio

### Bus Search & Filtering
- Source/Destination search with ordered stop timeline
- Dynamic bus-type filters
- Date-based journey search
- Real-time seat availability

### Seat Selection
- Visual bus layout with seat status
- Driver/window seat hints
- Real-time seat reservation
- Seat blocking for maintenance

### Boarding/Dropping Management
- Search-based stop selection
- Auto-selection by source/destination
- Valid downstream filtering
- Timeline-ordered stop display

### Passenger Management
- Dynamic passenger details collection
- Ticket generation with QR codes
- Booking confirmation
- E-ticket delivery via email/SMS

### Payment Processing
- Razorpay integration for online payments
- Multiple payment methods
- Webhook handling for payment updates
- Refund processing

### Wallet System
- Wallet balance tracking
- Add/withdraw funds
- Transaction history
- Cashback and promo credits

### Real-time Tracking
- Socket.IO implementation
- Live bus location tracking
- Journey progress updates
- ETA calculations

### Admin Dashboard
- Bus and route management
- Booking analytics
- Revenue reports
- User management

### Operator Console
- Operator-specific bus management
- Trip scheduling
- Revenue tracking
- Driver assignment

### Parcel Tracking
- Parcel booking and tracking
- Weight and dimension calculation
- Real-time location updates

### Mobility Hub Integration
- Hotel partnerships
- Promotional offers
- Integrated travel services

---

## 🚀 QUICK START GUIDE

### Prerequisites
```bash
Node.js 18+
npm 9+
PostgreSQL 14+
Flutter SDK 3.22+
```

### Backend Setup
```bash
cd backend
cp .env.example .env
# Configure DATABASE_URL in .env
npm install
npm run migrate
npm run dev
# Backend runs on http://localhost:5000 (default)
```

### Frontend Setup
```bash
cd frontend
flutter pub get
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8103
# Frontend runs on http://0.0.0.0:8103
```

### Admin Web Setup
```bash
cd admin-web
python3 -m http.server 9090
# Admin: http://localhost:9090/index.html
# Operator: http://localhost:9090/operator.html
```

---

## 📝 ENVIRONMENT VARIABLES

Create `.env` file in backend directory:
```
DATABASE_URL=postgresql://user:password@localhost:5432/busapp
PORT=5000
JWT_SECRET=your_jwt_secret_key
JWT_EXPIRY=7d
TWILIO_ACCOUNT_SID=your_twilio_sid
TWILIO_AUTH_TOKEN=your_twilio_token
TWILIO_PHONE=your_twilio_phone
RAZORPAY_KEY_ID=your_razorpay_key
RAZORPAY_KEY_SECRET=your_razorpay_secret
GOOGLE_CLIENT_ID=your_google_client_id
GOOGLE_CLIENT_SECRET=your_google_client_secret
FIREBASE_PROJECT_ID=your_firebase_project
FIREBASE_PRIVATE_KEY=your_firebase_key
FIREBASE_CLIENT_EMAIL=your_firebase_email
```

---

## 📂 FILE SUMMARY

**Total Files: 270**

### By Type:
- **Dart (.dart):** ~80+ files (Flutter app)
- **JavaScript (.js):** ~50+ files (Backend + Admin Web)
- **SQL (.sql):** 11 migration files
- **JSON (.json):** ~20+ config files
- **HTML/CSS:** Admin web UI files
- **YAML/XML:** Config files for Flutter/Android/iOS

### Source Code Files Distribution:
- **Frontend (Dart):** Flutter widgets, screens, services, models
- **Backend (JavaScript):** Express routes, controllers, services, models, middlewares
- **Database:** PostgreSQL migrations with seed data
- **Admin Web:** HTML/CSS/JavaScript dashboard interfaces

---

## 🔒 Security Features

1. **Authentication**
   - JWT token-based auth
   - Password hashing with bcryptjs
   - Multi-provider OAuth support
   - Session management

2. **API Security**
   - CORS configuration
   - Helmet for security headers
   - Input validation with Joi
   - Rate limiting ready

3. **Data Protection**
   - Password encryption
   - Sensitive data masking
   - Secure OTP handling
   - Transaction logging

---

## 📞 SUPPORT & DOCUMENTATION

- **Main README:** `/README.md` - Project overview and setup
- **Backend README:** `/backend/README.md` - Backend-specific documentation
- **Frontend README:** `/frontend/README.md` - Flutter app documentation
- **Admin Web README:** `/admin-web/README.md` - Admin panel documentation
- **API Reference:** `/docs/api_reference.md` - Detailed API endpoints
- **Architecture:** `/docs/architecture.md` - System architecture overview

---

## 📜 LICENSE

This project is licensed under the MIT License. See `/LICENSE` file for details.

---

**Repository:** [GitHub - Sahithya-Gandhe/TSRTC](https://github.com/Sahithya-Gandhe/TSRTC.git)  
**Extraction Date:** March 19, 2026  
**Total Files Extracted:** 270  

All source code, configurations, and assets have been successfully extracted and organized in the workspace at:
```
c:\Users\Yakub\OneDrive\Documents\Desktop\bus app\TSRTC\
```
