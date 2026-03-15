# API Reference

Base URL: `http://localhost:5000/api`

## Auth

- `POST /auth/register`
  - body: `{ phone, email?, name? }`
- `POST /auth/login`
  - body: `{ phone }`
- `POST /auth/verify-otp`
  - body: `{ phone, otp }`

## Bus Search

- `GET /buses/search?source=Hyderabad&destination=Bengaluru&journeyDate=2026-03-20`
- `GET /buses/:id`
- `GET /buses/:id/seats`
- `GET /buses/:id/boarding`

## Bookings (Bearer auth)

- `POST /bookings/create`
  - body: `{ scheduleId, boardingPointId, droppingPointId, seats[], passengers[], totalFare }`
- `GET /bookings/user`
- `POST /bookings/cancel`
  - body: `{ bookingId }`

## Payments (Bearer auth)

- `POST /payments/initiate`
  - body: `{ bookingId, amount, upiId }`
- `POST /payments/verify`
  - body: `{ bookingId, paymentStatus, providerPaymentId? }`

## Payments Webhook (Razorpay)

- `POST /payments/webhook`
  - header: `x-razorpay-signature`
  - body: Razorpay event payload (raw JSON)

## Wallet (Bearer auth)

- `GET /wallet/balance`
- `GET /wallet/history`
- `POST /wallet/transfer`
  - body: `{ amount, description? }`

## Tracking

- `GET /tracking/live?city=Hyderabad`
- `GET /tracking/:busId`
- `GET /tracking/:busId/stops`
- `POST /tracking/update`
  - body: `{ busId, latitude, longitude, speed?, heading?, eta? }`

## Admin

- `POST /admin/login`
- `GET /admin/dashboard`
- `GET /admin/bookings`
- `GET /admin/revenue`
- `GET /admin/manage/:entity`

## Operator

- `POST /operator/login`
- `GET /operator/buses`
- `GET /operator/routes`
- `GET /operator/schedules`
- `GET /operator/bookings`
