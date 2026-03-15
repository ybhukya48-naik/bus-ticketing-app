# BussApp / TGSRTCNEW

Full-stack bus ticket booking platform with Flutter client, Node.js backend, PostgreSQL data layer, and static admin/operator dashboards.

This repository currently includes:

- Consumer booking app (Flutter): search, seat selection, boarding selection, passenger details, payment flow, booking history, ticket, wallet, tracking, help, account
- Backend API (Express): auth, buses, bookings, seats, payments, wallet, tracking, transport sync, admin, operator, driver
- Database migrations and seed data for route and stop networks (including Warangal route improvements)
- Static admin/operator web pages

## Monorepo Structure

- `frontend/` Flutter client app
- `backend/` Express API + PostgreSQL migrations + Socket.IO setup
- `admin-web/` static admin/operator panels (HTML/CSS/JS)
- `docs/` extra architecture/reference docs

## Technology Stack

- Frontend: Flutter, Provider, GoRouter, Dio, Google Maps, Firebase (core/messaging), Google Sign-In
- Backend: Node.js, Express, PostgreSQL (pg), JWT, Joi, Twilio, Google Auth, Socket.IO
- Payments: Razorpay initiate/verify/webhook flow
- Infra: dotenv config, morgan logging, helmet, cors

## End-to-End User Flow (Implemented)

1. Splash -> home screen
2. Source/destination search and journey date selection
3. Bus result list with dynamic bus type filters
4. Bus details with boarding/dropping stop counts
5. Seat selection with visual bus layout frame + driver/window hints
6. Boarding and dropping stop selection with search + timeline ordering
7. Passenger details and booking creation
8. Payment flow
9. Booking confirmation and ticket screen
10. Booking history, help, account, wallet, and live tracking tabs

## Recent Functional Improvements Implemented

- Direction-safe source/destination bus search using ordered stop timeline joins in backend
- Dynamic bus-type visibility in results (not static chips)
- Login resume behavior: user returns to pending protected route after auth
- Bus metadata persistence across flow (operator, bus type/number, timings)
- Functional Modify button from results back to editable home search
- Boarding/dropping screen improved with search, auto-selection by source/destination, and valid downstream dropping filtering
- Passenger and ticket context made dynamic instead of static placeholders
- Bookings empty state and refresh UX
- Help screen now uses recent trips + recent issues
- Account sections moved to dedicated screens

## Quick Start

### Prerequisites

- Node.js 18+
- npm 9+
- Flutter SDK 3.22+
- Dart SDK compatible with `frontend/pubspec.yaml`
- PostgreSQL 14+

### 1. Backend Setup

```bash
cd backend
cp .env.example .env
npm install
npm run migrate
npm run dev
```

Backend default: `http://localhost:5050`

### 2. Frontend Setup

```bash
cd frontend
flutter pub get
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8103
```

Frontend default (web-server): `http://0.0.0.0:8103`

### 3. Admin Web Panels

```bash
cd admin-web
python3 -m http.server 9090
```

URLs:

- Admin: `http://localhost:9090/index.html`
- Operator: `http://localhost:9090/operator.html`

## Backend API Surface

Base URL: `/api`

- Auth: `/auth/register`, `/auth/login`, `/auth/send-otp`, `/auth/verify-otp`, `/auth/register-password`, `/auth/login-password`, `/auth/google`, `/auth/login-phone`, `/auth/me`
- Buses: `/buses/search`, `/buses/cities`, `/buses/:id`, `/buses/:id/seats`, `/buses/:id/boarding`
- Bookings: `/bookings/create`, `/bookings/user`, `/bookings/:bookingId/ticket`, `/bookings/scan/:bookingId`, `/bookings/cancel`
- Seats: `/seats/lock`, `/seats/release`
- Payments: `/payments/initiate`, `/payments/verify`, `/payments/webhook`
- Wallet: `/wallet/balance`, `/wallet/history`, `/wallet/transfer`
- Tracking: `/tracking/live`, `/tracking/bus/:busId`, `/tracking/bus/:busId/route`, `/tracking/:busId/stops`, `/tracking/update`
- Admin: `/admin/login`, `/admin/dashboard`, `/admin/bookings`, `/admin/revenue`, `/admin/tracking/live`, `/admin/manage/:entity`, `/admin/refunds`
- Operator: `/operator/login`, `/operator/buses`, `/operator/routes`, `/operator/schedules`, `/operator/bookings`
- Driver: `/driver/location`
- Transport: `/transport/tgsrtc/sync-routes`, `/transport/tgsrtc/tracking`

## Configuration

Key env vars are documented in `backend/.env.example`, including:

- DB and server: `PORT`, `DATABASE_URL`, `JWT_SECRET`
- Auth providers: `GOOGLE_CLIENT_ID`, Twilio/MSG91 keys
- Payments: `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, `RAZORPAY_WEBHOOK_SECRET`
- Maps and notifications: `GOOGLE_MAPS_API_KEY`, `FCM_*`
- Admin bootstrap creds and TGSRTC sync variables

## Deploy Node Backend On Render

This repo now includes a Render Blueprint file: `render.yaml`.

### Option A: Blueprint deploy (recommended)

1. Push repository to GitHub (already done).
2. In Render dashboard, choose **New +** -> **Blueprint**.
3. Select this repository.
4. Render reads `render.yaml` and creates:
	- one web service (`tgsrtcnew-backend`)
	- one PostgreSQL database (`tgsrtcnew-db`)
5. Fill secret env vars in Render (those marked `sync: false`).
6. Deploy.

### Option B: Manual service deploy

If you do not use blueprint:

- Runtime: Node
- Root directory: `backend`
- Build command: `npm ci`
- Start command: `npm start`
- Health check path: `/health`
- Add all env vars from `backend/.env.example`

### Run migrations on Render database

After service and DB are live, open Render Shell for the backend service and run:

```bash
cd backend
npm run migrate
```

Then verify:

- `GET https://<your-render-service>.onrender.com/health`
- Bus search endpoint with real query params

## Build Android APK (Connected To Render Backend)

Because APK cannot call localhost, pass the Render API URL using dart define.

### 1. Build release APK

```bash
cd frontend
flutter clean
flutter pub get
flutter build apk --release --dart-define=API_BASE_URL=https://<your-render-service>.onrender.com/api
```

Output APK:

- `frontend/build/app/outputs/flutter-apk/app-release.apk`

### 2. Build split-per-ABI APKs (smaller size)

```bash
flutter build apk --release --split-per-abi --dart-define=API_BASE_URL=https://<your-render-service>.onrender.com/api
```

### 3. Optional AAB for Play Store

```bash
flutter build appbundle --release --dart-define=API_BASE_URL=https://<your-render-service>.onrender.com/api
```

## APK + Server Checklist

- Backend service status is healthy on Render
- Database migrations completed on Render DB
- CORS allows your mobile/web origins (current backend uses broad CORS)
- `API_BASE_URL` points to Render URL ending with `/api`
- Razorpay/Twilio/Google/Firebase production keys configured in Render env

## What Is Still Needed For Fullest Production Readiness

### High priority

- Add robust automated test coverage (unit + integration + widget + end-to-end)
- Add CI/CD pipeline with lint, test, build, and migration safety checks
- Harden auth session handling: refresh tokens, token revocation, device sessions
- Implement idempotency and replay protection for payment callbacks
- Complete role-based protections on all operator/admin write endpoints

### Product quality

- Improve error handling and retry UX across all API failures
- Add localization, accessibility audit, and responsive QA matrix
- Add richer ticket formatting and downloadable/shareable artifact consistency
- Add observability: structured logs, tracing, metrics, alerting

### Data and operations

- Add migration rollback strategy and schema version dashboards
- Add data archival strategy for old bookings and tracking logs
- Implement complete fraud/risk checks for wallet and refunds
- Add rate limiting and abuse protection middleware

## Known Development Notes

- On web-server device, Flutter hot reload/restart may occasionally time out due to websocket/debug proxy behavior; rerun or use Chrome device for smoother cycle.
- Dependency update notices in flutter pub output are informational unless you choose to upgrade.

## Additional Module Docs

- Backend details: `backend/README.md`
- Frontend details: `frontend/README.md`
- Admin web details: `admin-web/README.md`
# TSRTC
