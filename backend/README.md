# Backend (Node.js + Express) - BussApp

Backend API service for bus search, booking, seat locking, payment lifecycle, wallet, and tracking.

## Stack

- Node.js + Express
- PostgreSQL via pg
- JWT auth + role middleware
- Joi validation in controller/service flows
- Socket.IO for tracking updates
- Twilio/MSG91 integration points for OTP
- Google auth + Firebase integration points

## Runtime

- Entry: server.js
- Express app: src/app.js
- API prefix: /api
- Health endpoint: /health
- Default port: 5050

## Folder Structure

- routes/: API routing modules
- controllers/: request orchestration
- models/: DB query layer
- services/: reusable business logic (tracking simulator, etc.)
- migrations/: schema and seed migrations
- middlewares/: auth, errors, request protections
- config/: DB and app configuration
- sockets/: realtime socket initialization
- utils/: migration runner and helpers

## Scripts

```bash
npm install
npm run migrate
npm run dev
npm start
```

## Environment Variables

Copy and edit env file:

```bash
cp .env.example .env
```

Important variables:

- PORT
- DATABASE_URL
- JWT_SECRET
- GOOGLE_CLIENT_ID
- TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN, TWILIO_PHONE_NUMBER
- MSG91_AUTH_KEY, MSG91_SENDER_ID, FAST2SMS_API_KEY
- RAZORPAY_KEY_ID, RAZORPAY_KEY_SECRET, RAZORPAY_WEBHOOK_SECRET
- GOOGLE_MAPS_API_KEY
- FCM_PROJECT_ID, FCM_CLIENT_EMAIL, FCM_PRIVATE_KEY
- ADMIN_EMAIL, ADMIN_PASSWORD
- TGSRTC_API_BASE_URL, TGSRTC_API_TOKEN

## Migrations

Current migration chain:

- 001_init.sql
- 002_seed.sql
- 003_tracking_payment_enhancements.sql
- 004_realistic_routes_seed.sql
- 005_seat_engine.sql
- 006_auth_multi_provider.sql
- 007_user_auth_profiles.sql
- 008_bus_data_variation.sql
- 009_warangal_routes_boost.sql
- 010_warangal_stop_network.sql

These migrations include schema, seed, tracking/payment enhancements, seat engine, auth updates, and Warangal route/stop enrichments.

## API Map

### Auth

- POST /api/auth/register
- POST /api/auth/login
- POST /api/auth/send-otp
- POST /api/auth/verify-otp
- POST /api/auth/register-password
- POST /api/auth/login-password
- POST /api/auth/google
- POST /api/auth/login-phone
- GET /api/auth/me

### Buses

- GET /api/buses/search
- GET /api/buses/cities
- GET /api/buses/:id
- GET /api/buses/:id/seats
- GET /api/buses/:id/boarding

### Bookings

- POST /api/bookings/create
- GET /api/bookings/user
- GET /api/bookings/:bookingId/ticket
- GET /api/bookings/scan/:bookingId
- POST /api/bookings/cancel

### Seats

- POST /api/seats/lock
- POST /api/seats/release

### Payments

- POST /api/payments/initiate
- POST /api/payments/verify
- POST /api/payments/webhook

### Wallet

- GET /api/wallet/balance
- GET /api/wallet/history
- POST /api/wallet/transfer

### Tracking

- GET /api/tracking/live
- GET /api/tracking/bus/:busId
- GET /api/tracking/bus/:busId/route
- GET /api/tracking/:busId/stops
- GET /api/tracking/:busId
- POST /api/tracking/update

### Admin

- POST /api/admin/login
- GET /api/admin/dashboard
- GET /api/admin/bookings
- GET /api/admin/revenue
- GET /api/admin/tracking/live
- GET /api/admin/manage/:entity
- POST /api/admin/refunds

### Operator

- POST /api/operator/login
- GET /api/operator/buses
- GET /api/operator/routes
- GET /api/operator/schedules
- GET /api/operator/bookings
- POST /api/operator/buses
- POST /api/operator/routes
- POST /api/operator/schedules

### Driver

- POST /api/driver/location

### Transport

- POST /api/transport/tgsrtc/sync-routes
- GET /api/transport/tgsrtc/tracking

## Security and Data Notes

- Auth-protected routes use auth middleware and role checks where configured.
- Payment webhook is mounted with raw body parsing for signature verification.
- Seat locking flow is designed to prevent race conditions/double booking.

## Remaining Work To Reach Full Production State

### API correctness and robustness

- Complete endpoint-level validation and standardized error contracts
- Add idempotency keys for booking and payment mutation endpoints
- Add stricter permission checks for operator/admin create flows

### Operations and scalability

- Add Redis for cache, seat lock TTL, and distributed coordination
- Add rate limiting, WAF strategy, and abuse throttling
- Add tracing/metrics dashboards and alerting

### Quality and delivery

- Add automated test suites (unit/integration/contract)
- Add OpenAPI spec generation and API versioning strategy
- Add CI/CD with migration checks and rollback policies
