# Architecture Overview

## Backend Layers

- `routes`: API contracts and path mapping
- `controllers`: request/response orchestration
- `services`: domain logic (search, booking, payment, wallet, tracking)
- `models`: SQL query layer
- `middlewares`: auth and error handling
- `sockets`: real-time tracking broadcasting

## Booking + Payment Flow

1. Search schedules by source/destination/date
2. Fetch seats for selected schedule
3. Create booking (`payment_pending`) with seat lock transaction
4. Initiate payment via UPI intent / Razorpay order
5. Verify payment and mark booking `confirmed`
6. Generate and deliver ticket + push notification

## Tracking Flow

1. GPS device posts coordinates to `/api/tracking/update`
2. API stores coordinates in `tracking_data`
3. Socket server emits `tracking_update` to room `bus_<busId>`
4. Flutter map receives update and moves bus marker

## Push Notification Flow

1. Flutter obtains FCM token
2. Save token in `users.fcm_token`
3. Trigger server notifications for:
   - booking confirmed
   - delay alerts
   - promotional campaigns

## Scalability Plan

- Add Redis for OTP cache and seat-lock expiration
- Add background queue (BullMQ/SQS) for notifications and ticket generation
- Move to microservices per domain (search, booking, payment, notification)
- Use read replicas and partitioning for bookings/tracking data
