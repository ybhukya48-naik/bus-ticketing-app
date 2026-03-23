# TSRTC Bus Booking App - Complete Source Code Reference

**Repository:** https://github.com/Sahithya-Gandhe/TSRTC.git  
**Extracted:** March 19, 2026  

---

## 🔴 BACKEND SOURCE CODE

### 1. Server Entry Point (`backend/server.js`)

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

---

### 2. Express App Setup (`backend/src/app.js`)

```javascript
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const routes = require('../routes');
const { notFoundHandler, errorHandler } = require('../middlewares/errorMiddleware');

const app = express();

app.use(cors());
app.use(helmet());
app.use(morgan('dev'));

// Razorpay webhook requires raw body for signature verification.
app.use('/api/payments/webhook', express.raw({ type: 'application/json' }));
app.use(express.json());

app.get('/health', (_req, res) => {
  res.json({ status: 'ok', service: 'bussapp-backend' });
});

app.get('/api/health', (_req, res) => {
  res.json({ status: 'ok', service: 'bussapp-backend' });
});

// Root route: helpful status for browsers and load balancers
app.get('/', (_req, res) => {
  res.json({ status: 'ok', service: 'bussapp-backend', message: 'TSRTC backend running' });
});

app.use('/api', routes);
// Backward compatibility for clients still calling non-/api endpoints.
app.use(routes);
app.use(notFoundHandler);
app.use(errorHandler);

module.exports = app;
```

---

### 3. Database Configuration (`backend/config/db.js`)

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

### 4. Authentication Middleware (`backend/middlewares/authMiddleware.js`)

```javascript
const jwt = require('jsonwebtoken');

function authMiddleware(req, res, next) {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({ message: 'Authorization token missing' });
  }

  try {
    const token = authHeader.split(' ')[1];
    const payload = jwt.verify(token, process.env.JWT_SECRET);
    req.user = payload;
    next();
  } catch (error) {
    return res.status(401).json({ message: 'Invalid or expired token' });
  }
}

function optionalAuthMiddleware(req, _res, next) {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return next();
  }

  try {
    const token = authHeader.split(' ')[1];
    const payload = jwt.verify(token, process.env.JWT_SECRET);
    req.user = payload;
  } catch (_) {
    // Continue as guest if token is missing/invalid.
  }
  return next();
}

function requireRole(role) {
  return (req, res, next) => {
    if (!req.user || req.user.role !== role) {
      return res.status(403).json({ message: 'Forbidden: insufficient permissions' });
    }
    return next();
  };
}

module.exports = { authMiddleware, optionalAuthMiddleware, requireRole };
```

---

### 5. User Model (`backend/models/userModel.js`)

```javascript
const db = require('../config/db');

async function createUser({ phone, email, name }) {
  const query = `
    INSERT INTO users (phone, phone_number, email, full_name, name, auth_provider)
    VALUES ($1, $1, $2, $3, $3, 'phone_otp')
    ON CONFLICT (phone_number) DO UPDATE
    SET email = EXCLUDED.email,
        full_name = EXCLUDED.full_name,
        name = EXCLUDED.name,
        auth_provider = 'phone_otp',
        updated_at = NOW()
    RETURNING id, phone_number, email, name, full_name, username, auth_provider
  `;
  const { rows } = await db.query(query, [phone, email || null, name || null]);
  await ensureUserProfile(rows[0].id);
  return rows[0];
}

async function findUserByPhone(phone) {
  const { rows } = await db.query(
    `SELECT id, phone, phone_number, email, full_name, name, username, password_hash,
            google_sub, google_id, auth_provider
     FROM users
     WHERE phone_number = $1 OR phone = $1
     LIMIT 1`,
    [phone]
  );
  return rows[0] || null;
}

async function createPasswordUser({ username, passwordHash, phone, email, name }) {
  const query = `
    INSERT INTO users (username, password_hash, phone, phone_number, email, full_name, name, auth_provider)
    VALUES ($1, $2, $3, $3, $4, $5, $5, 'password')
    RETURNING id, phone_number, email, name, full_name, username, auth_provider
  `;
  const values = [username, passwordHash, phone || null, email || null, name || null];
  const { rows } = await db.query(query, values);
  await ensureUserProfile(rows[0].id);
  return rows[0];
}

async function findUserByIdentifier(identifier) {
  const query = `
    SELECT id, phone, phone_number, email, full_name, name, username, password_hash,
           google_sub, google_id, auth_provider
    FROM users
    WHERE lower(username) = lower($1)
       OR phone_number = $1
       OR phone = $1
       OR lower(email) = lower($1)
    LIMIT 1
  `;
  const { rows } = await db.query(query, [identifier]);
  return rows[0] || null;
}

async function findUserByGoogleSub(googleSub) {
  const query = `
    SELECT id, phone, phone_number, email, full_name, name, username, password_hash,
           google_sub, google_id, auth_provider
    FROM users
    WHERE google_sub = $1 OR google_id = $1
    LIMIT 1
  `;
  const { rows } = await db.query(query, [googleSub]);
  return rows[0] || null;
}

async function upsertGoogleUser({ googleSub, email, name }) {
  const query = `
    INSERT INTO users (google_sub, google_id, email, full_name, name, auth_provider)
    VALUES ($1, $1, $2, $3, $3, 'google')
    ON CONFLICT (google_sub) DO UPDATE
    SET email = EXCLUDED.email,
        full_name = EXCLUDED.full_name,
        name = EXCLUDED.name,
        google_id = EXCLUDED.google_id,
        auth_provider = 'google',
        updated_at = NOW()
    RETURNING id, phone_number, email, name, full_name, username, auth_provider
  `;
  const { rows } = await db.query(query, [googleSub, email || null, name || null]);
  await ensureUserProfile(rows[0].id);
  return rows[0] || null;
}

async function updateLastLogin(userId) {
  await db.query('UPDATE users SET last_login = NOW(), updated_at = NOW() WHERE id = $1', [userId]);
}

async function ensureUserProfile(userId) {
  await db.query(
    `INSERT INTO user_profiles (user_id)
     VALUES ($1)
     ON CONFLICT (user_id) DO NOTHING`,
    [userId]
  );
}
```

---

### 6. Authentication Service (`backend/services/authService.js`)

```javascript
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');
const { OAuth2Client } = require('google-auth-library');
const {
  createUser,
  findUserByPhone,
  createPasswordUser,
  findUserByIdentifier,
  upsertGoogleUser,
  updateLastLogin,
  getUserWithProfileById,
} = require('../models/userModel');
const { storeOtp, fetchLatestActiveOtp, markOtpUsed } = require('../models/otpModel');
const { sendOtpSms } = require('./smsService');

const googleClient = new OAuth2Client(process.env.GOOGLE_CLIENT_ID);

function generateOtp() {
  return Math.floor(100000 + Math.random() * 900000).toString();
}

function signToken(user) {
  return jwt.sign(
    {
      id: user.id,
      phone: user.phone_number || user.phone,
      username: user.username,
      email: user.email,
      role: 'user',
    },
    process.env.JWT_SECRET,
    { expiresIn: '7d' }
  );
}

function toPublicUser(user) {
  return {
    id: user.id,
    name: user.name || user.full_name || null,
    email: user.email || null,
    username: user.username || null,
    phoneNumber: user.phone_number || user.phone || null,
    authProvider: user.auth_provider || null,
  };
}

async function registerUser(payload) {
  const email = payload.email?.trim().toLowerCase();
  const password = payload.password;
  const name = payload.name?.trim();
  const username = payload.username?.trim();
  const phone = (payload.phoneNumber || payload.phone || '').trim();

  if (!email || !password || !name || !phone) {
    const error = new Error('Name, email, password and mobile number are required');
    error.statusCode = 400;
    throw error;
  }

  const existing = await findUserByIdentifier(email);
  if (existing) {
    const error = new Error('Email already registered');
    error.statusCode = 409;
    throw error;
  }

  const passwordHash = await bcrypt.hash(password, 10);
  const user = await createPasswordUser({
    username: username || email.split('@')[0],
    passwordHash,
    phone,
    email,
    name,
  });
  await updateLastLogin(user.id);
  const token = signToken(user);
  return { user: toPublicUser(user), token };
}

async function loginUser(payload) {
  const identifier = payload.identifier?.trim();
  const password = payload.password;
  if (!identifier || !password) {
    const error = new Error('Email/username and password are required');
    error.statusCode = 400;
    throw error;
  }

  const user = await findUserByIdentifier(identifier);
  if (!user || !user.password_hash) {
    const error = new Error('Invalid credentials');
    error.statusCode = 401;
    throw error;
  }

  const ok = await bcrypt.compare(password, user.password_hash);
  if (!ok) {
    const error = new Error('Invalid credentials');
    error.statusCode = 401;
    throw error;
  }

  await updateLastLogin(user.id);
  const token = signToken(user);
  return { user: toPublicUser(user), token };
}

async function sendUserOtp(phone) {
  if (!phone) {
    const error = new Error('Phone number is required');
    error.statusCode = 400;
    throw error;
  }

  const otp = generateOtp();
  await storeOtp(phone, otp);
  // In production, actually send SMS via Twilio
  await sendOtpSms(phone, otp);
  
  return { message: 'OTP sent successfully', phone };
}

async function verifyUserOtp(phone, otp) {
  if (!phone || !otp) {
    const error = new Error('Phone number and OTP are required');
    error.statusCode = 400;
    throw error;
  }

  const stored = await fetchLatestActiveOtp(phone);
  if (!stored || stored.otp_value !== otp) {
    const error = new Error('Invalid OTP');
    error.statusCode = 401;
    throw error;
  }

  // Mark OTP as used
  await markOtpUsed(stored.id);

  // Find or create user
  let user = await findUserByPhone(phone);
  if (!user) {
    user = await createUser({ phone });
  }
  
  await updateLastLogin(user.id);
  const token = signToken(user);
  return { user: toPublicUser(user), token };
}

async function loginWithGoogle(payload) {
  const { idToken } = payload;
  if (!idToken) {
    const error = new Error('ID token required');
    error.statusCode = 400;
    throw error;
  }

  const ticket = await googleClient.verifyIdToken({ idToken });
  const { sub, email, name } = ticket.getPayload();

  let user = await findUserByGoogleSub(sub);
  if (!user) {
    user = await upsertGoogleUser({ googleSub: sub, email, name });
  }

  await updateLastLogin(user.id);
  const token = signToken(user);
  return { user: toPublicUser(user), token };
}

async function getCurrentUser(userId) {
  const user = await getUserWithProfileById(userId);
  if (!user) {
    const error = new Error('User not found');
    error.statusCode = 404;
    throw error;
  }
  return { user: toPublicUser(user) };
}

module.exports = {
  registerUser,
  loginUser,
  sendUserOtp,
  verifyUserOtp,
  registerWithPassword,
  loginWithPassword,
  loginWithGoogle,
  getCurrentUser,
};
```

---

### 7. Auth Controller (`backend/controllers/authController.js`)

```javascript
const {
  registerUser,
  loginUser,
  sendUserOtp,
  verifyUserOtp,
  registerWithPassword,
  loginWithPassword,
  loginWithGoogle,
  getCurrentUser,
} = require('../services/authService');

async function register(req, res, next) {
  try {
    const result = await registerUser(req.body);
    res.status(201).json(result);
  } catch (error) {
    next(error);
  }
}

async function login(req, res, next) {
  try {
    const result = await loginUser(req.body);
    res.json(result);
  } catch (error) {
    next(error);
  }
}

async function sendOtp(req, res, next) {
  try {
    const result = await sendUserOtp(req.body.phoneNumber || req.body.phone);
    res.json(result);
  } catch (error) {
    next(error);
  }
}

async function verifyOtp(req, res, next) {
  try {
    const result = await verifyUserOtp(req.body.phoneNumber || req.body.phone, req.body.otp);
    res.json(result);
  } catch (error) {
    next(error);
  }
}

async function registerPassword(req, res, next) {
  try {
    const result = await registerWithPassword(req.body);
    res.status(201).json(result);
  } catch (error) {
    next(error);
  }
}

async function loginPassword(req, res, next) {
  try {
    const result = await loginWithPassword(req.body);
    res.json(result);
  } catch (error) {
    next(error);
  }
}

async function googleSignIn(req, res, next) {
  try {
    const result = await loginWithGoogle(req.body);
    res.json(result);
  } catch (error) {
    next(error);
  }
}

async function me(req, res, next) {
  try {
    const result = await getCurrentUser(req.user.id);
    res.json(result);
  } catch (error) {
    next(error);
  }
}

module.exports = {
  register,
  login,
  sendOtp,
  verifyOtp,
  registerPassword,
  loginPassword,
  googleSignIn,
  me,
};
```

---

### 8. Auth Routes (`backend/routes/authRoutes.js`)

```javascript
const express = require('express');
const {
  register,
  login,
  sendOtp,
  verifyOtp,
  registerPassword,
  loginPassword,
  googleSignIn,
  me,
} = require('../controllers/authController');
const { authMiddleware } = require('../middlewares/authMiddleware');

const router = express.Router();

router.post('/register', register);
router.post('/login', login);
router.post('/send-otp', sendOtp);
router.post('/verify-otp', verifyOtp);
router.post('/register-password', registerPassword);
router.post('/login-password', loginPassword);
router.post('/google', googleSignIn);
router.post('/login-phone', sendOtp);
router.get('/me', authMiddleware, me);

module.exports = router;
```

---

### 9. Booking Controller (`backend/controllers/bookingController.js`)

```javascript
const bookingService = require('../services/bookingService');

async function createBooking(req, res, next) {
  try {
    const booking = await bookingService.createBooking({ ...req.body, userId: req.user.id });
    res.status(201).json(booking);
  } catch (error) {
    next(error);
  }
}

async function getUserBookings(req, res, next) {
  try {
    const bookings = await bookingService.listUserBookings(req.user.id);
    res.json({ bookings });
  } catch (error) {
    next(error);
  }
}

async function cancelBooking(req, res, next) {
  try {
    const cancelled = await bookingService.cancelBooking({
      bookingId: req.body.bookingId,
      userId: req.user.id
    });
    res.json(cancelled);
  } catch (error) {
    next(error);
  }
}

async function getTicket(req, res, next) {
  try {
    const ticket = await bookingService.getTicket(req.params.bookingId, req.user.id);
    res.json(ticket);
  } catch (error) {
    next(error);
  }
}

async function scanTicket(req, res, next) {
  try {
    const ticket = await bookingService.getTicketByScan(req.params.bookingId);
    res.json(ticket);
  } catch (error) {
    next(error);
  }
}

module.exports = { createBooking, getUserBookings, cancelBooking, getTicket, scanTicket };
```

---

### 10. Routes Index (`backend/routes/index.js`)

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

### 11. Socket.IO Tracking (`backend/sockets/trackingSocket.js`)

```javascript
const { Server } = require('socket.io');

let io;

function initSocket(server) {
  io = new Server(server, {
    cors: {
      origin: '*',
      methods: ['GET', 'POST']
    }
  });

  io.on('connection', (socket) => {
    socket.on('join_bus_tracking', (busId) => {
      socket.join(`bus_tracking_${busId}`);
      socket.join(`bus_${busId}`);
    });

    socket.on('disconnect', () => {
      // No-op for now.
    });
  });

  return io;
}

function broadcastTrackingUpdate(busId, payload) {
  if (!io) {
    return;
  }

  io.to(`bus_tracking_${busId}`).emit('tracking_update', payload);
  io.to(`bus_${busId}`).emit('tracking_update', payload);
}

module.exports = { initSocket, broadcastTrackingUpdate };
```

---

### 12. Package Configuration (`backend/package.json`)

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

---

## 🔵 FRONTEND SOURCE CODE

### 13. Flutter Dependencies (`frontend/pubspec.yaml`)

```yaml
name: bussapp_frontend
description: Bus ticket booking app inspired by RedBus and AbhiBus
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: '>=3.3.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  google_fonts: ^6.2.1
  dio: ^5.8.0+1
  go_router: ^14.8.1
  google_maps_flutter: ^2.10.0
  socket_io_client: ^3.0.2
  intl: ^0.20.2
  flutter_animate: ^4.5.2
  firebase_core: ^3.13.0
  firebase_messaging: ^15.2.5
  google_sign_in: ^6.3.0
  flutter_secure_storage: ^9.2.2
  provider: ^6.1.2
  shimmer: ^3.0.0
  geolocator: ^13.0.2

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0

flutter:
  uses-material-design: true
  assets:
    - bussesdata.json
    - assets/images/
    - assets/icons/
    - assets/animations/
```

---

## 🟢 ADMIN WEB SOURCE CODE

### 14. Admin Web App (`admin-web/app.js`) - First 60 Lines

```javascript
const API_BASE = "http://localhost:5050/api";

const loginView = document.getElementById("loginView");
const dashboardView = document.getElementById("dashboardView");
const loginBtn = document.getElementById("loginBtn");
const refreshBtn = document.getElementById("refreshBtn");
const logoutBtn = document.getElementById("logoutBtn");
const createScheduleBtn = document.getElementById("createScheduleBtn");

let token = localStorage.getItem("adminToken") || "";
let adminEmail = localStorage.getItem("adminEmail") || "";

function authHeaders() {
  return {
    "Content-Type": "application/json",
    Authorization: `Bearer ${token}`,
  };
}

async function api(path, options = {}) {
  const response = await fetch(`${API_BASE}${path}`, options);
  const json = await response.json().catch(() => ({}));
  if (!response.ok) {
    throw new Error(json?.error || json?.message || "Request failed");
  }
  return json;
}

function setAuthState(isLoggedIn) {
  loginView.classList.toggle("hidden", isLoggedIn);
  dashboardView.classList.toggle("hidden", !isLoggedIn);
  if (isLoggedIn) {
    document.getElementById("adminIdentity").textContent = `Signed in as ${adminEmail}`;
  }
}

function statCard(title, value, sub) {
  return `
    <div class="card">
      <h3 style="margin-bottom: 4px;">${title}</h3>
      <div style="font-size: 28px; font-weight: 700;">${value}</div>
      <div class="muted">${sub || ""}</div>
    </div>
  `;
}

function renderRows(bodyId, rows) {
  document.getElementById(bodyId).innerHTML = rows.join("") || `<tr><td colspan="6" class="muted">No data</td></tr>`;
}

function renderLiveMap(buses) {
  const box = document.getElementById("liveMapBox");
  if (!buses.length) {
    box.innerHTML = `<p class="muted">No active buses.</p>`;
    return;
  }
  box.innerHTML = buses
    .map((b) => {
      const lat = Number(b.current_latitude || 0).toFixed(4);
      const lng = Number(b.current_longitude || 0).toFixed(4);
```

---

## 📚 DATABASE MIGRATIONS

### Key Migration Files Structure

The backend includes SQL migration files for database setup:

1. **001_init.sql** - Initialize core tables (users, buses, routes, bookings)
2. **002_seed.sql** - Seed initial data
3. **003_tracking_payment_enhancements.sql** - Add tracking and payment tables
4. **004_realistic_routes_seed.sql** - Seed realistic route data
5. **005_seat_engine.sql** - Create seat reservation tables
6. **006_auth_multi_provider.sql** - Add Google/Phone OTP auth columns
7. **007_user_auth_profiles.sql** - Create user profile tables
8. **008_bus_data_variation.sql** - Add bus type variations
9. **009_warangal_routes_boost.sql** - Add Warangal-specific routes
10. **010_warangal_stop_network.sql** - Create stop network for Warangal
11. **011_mobility_superapp_modules.sql** - Add parcel and hotel integrations

---

## 🗂️ KEY MODEL CLASSES

### Available Controllers
- `adminController.js` - Admin operations
- `authController.js` - Authentication
- `bookingController.js` - Booking management
- `busController.js` - Bus search and details
- `driverController.js` - Driver operations
- `mobilityHubController.js` - Hotels and promotions
- `operatorController.js` - Operator management
- `parcelController.js` - Parcel tracking
- `paymentController.js` - Payment processing
- `seatController.js` - Seat management
- `trackingController.js` - Real-time tracking
- `transportController.js` - Transport integration
- `walletController.js` - Wallet operations

### Available Services
- `authService.js` - Auth logic (OTP, Google, Password)
- `bookingService.js` - Booking creation and management
- `busService.js` - Bus search and filtering
- `etaService.js` - ETA calculations
- `mobilityHubService.js` - Hotel and promotion data
- `notificationService.js` - Push notifications
- `parcelService.js` - Parcel handling
- `paymentService.js` - Razorpay integration
- `pricingService.js` - Dynamic pricing
- `seatService.js` - Seat reservation engine
- `smsService.js` - Twilio SMS
- `ticketService.js` - Ticket generation
- `trackingService.js` - Live tracking
- `trackingSimulatorService.js` - Tracking simulation
- `transportIntegrationService.js` - Transport system sync
- `walletService.js` - Wallet operations

---

## 🚀 DEPLOYMENT

### Deployment Configuration (`render.yaml`)

The project includes Render deployment configuration for production deployment.

---

## 📝 SETUP & RUN

### Backend
```bash
cd backend
cp .env.example .env
npm install
npm run migrate
npm run dev
```

### Frontend
```bash
cd frontend
flutter pub get
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8103
```

### Admin Web
```bash
cd admin-web
python3 -m http.server 9090
```

---

## 🔐 Environment Variables Required

```
DATABASE_URL=postgresql://user:password@localhost:5432/busapp
PORT=5000
JWT_SECRET=your_jwt_secret
JWT_EXPIRY=7d
TWILIO_ACCOUNT_SID=...
TWILIO_AUTH_TOKEN=...
TWILIO_PHONE=...
RAZORPAY_KEY_ID=...
RAZORPAY_KEY_SECRET=...
GOOGLE_CLIENT_ID=...
GOOGLE_CLIENT_SECRET=...
FIREBASE_PROJECT_ID=...
FIREBASE_PRIVATE_KEY=...
FIREBASE_CLIENT_EMAIL=...
```

---

**Total Source Code Files Extracted: 270+**  
**Repository:** https://github.com/Sahithya-Gandhe/TSRTC.git  
**Location:** c:\\Users\\Yakub\\OneDrive\\Documents\\Desktop\\bus app\\TSRTC\\
