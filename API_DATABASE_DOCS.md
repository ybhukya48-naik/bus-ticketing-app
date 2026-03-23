# TSRTC Bus Booking - Complete API & Database Documentation

**Repository:** https://github.com/Sahithya-Gandhe/TSRTC.git  
**Extracted:** March 19, 2026  
**Total Files:** 270  

---

## 📡 API REFERENCE

**Base URL:** `http://localhost:5000/api` (or `/` for backward compatibility)

---

### 🔐 Authentication Endpoints

#### POST /auth/register
Register a new user with email and password.
```
Headers: Content-Type: application/json
Body: {
  "phone": "+919876543210",
  "email": "user@example.com",
  "name": "John Doe",
  "password": "secure_password"
}
Response: {
  "user": { "id", "name", "email", "phoneNumber", "username", "authProvider" },
  "token": "jwt_token_here"
}
```

#### POST /auth/login
Login with credentials (email/username and password).
```
Body: {
  "identifier": "email@example.com or username",
  "password": "password"
}
Response: {
  "user": { ... },
  "token": "jwt_token_here"
}
```

#### POST /auth/send-otp
Send OTP to phone number.
```
Body: {
  "phone": "+919876543210" or "phoneNumber"
}
Response: {
  "message": "OTP sent successfully",
  "phone": "+919876543210"
}
```

#### POST /auth/verify-otp
Verify OTP and authenticate.
```
Body: {
  "phone": "+919876543210",
  "otp": "123456"
}
Response: {
  "user": { ... },
  "token": "jwt_token_here"
}
```

#### POST /auth/register-password
Register user after OTP verification.
```
Body: {
  "phone": "+919876543210",
  "name": "John Doe",
  "email": "john@example.com",
  "username": "johndoe",
  "password": "secure_password"
}
Response: { "user": { ... }, "token": "..." }
```

#### POST /auth/login-password
Login with phone and password.
```
Body: {
  "phone": "+919876543210",
  "password": "password"
}
Response: { "user": { ... }, "token": "..." }
```

#### POST /auth/google
Google OAuth login.
```
Body: {
  "idToken": "google_id_token"
}
Response: { "user": { ... }, "token": "..." }
```

#### POST /auth/login-phone
Alias for /auth/send-otp
```
Same as send-otp
```

#### GET /auth/me (Protected)
Get current authenticated user profile.
```
Headers: Authorization: Bearer {token}
Response: {
  "user": { "id", "name", "email", "phoneNumber", "username", "authProvider" }
}
```

---

### 🚌 Bus Search Endpoints

#### GET /buses/search
Search available buses by source, destination, and date.
```
Query Parameters:
  - source: string (e.g., "Hyderabad")
  - destination: string (e.g., "Bengaluru")
  - journeyDate: string (e.g., "2026-03-20")
  - busType?: string (filter by bus type)

Response: [
  {
    "id": "bus123",
    "busNumber": "ABC-123",
    "operatorId": "op1",
    "busType": "AC Sleeper",
    "capacity": 42,
    "totalSeats": 42,
    "availableSeats": 15,
    "departureTime": "15:30",
    "arrivalTime": "22:45",
    "baseFare": 500,
    "amenities": ["WiFi", "AC", "Pillows"],
    "driverId": "drv1"
  }
]
```

#### GET /buses/:busId
Get detailed information about a specific bus.
```
Response: {
  "id": "bus123",
  "busNumber": "ABC-123",
  "operatorId": "op1",
  "busType": "AC Sleeper",
  "capacity": 42,
  "amenities": ["WiFi", "AC"],
  "driverId": "drv1",
  "currentLatitude": 17.3850,
  "currentLongitude": 78.4867,
  "currentStatus": "on_route"
}
```

#### GET /buses/:busId/seats
Get seat layout and availability for a bus.
```
Response: [
  {
    "seatId": "seat1",
    "seatNumber": "1A",
    "status": "available", // available | booked | blocked
    "fare": 500,
    "seatType": "window" | "aisle" | "middle"
  }
]
```

#### GET /buses/:busId/boarding
Get boarding points for a bus journey.
```
Response: [
  {
    "boardingPointId": "bp1",
    "boardingPointName": "Jubilee Hills",
    "latitude": 17.3850,
    "longitude": 78.4867,
    "arrivalTime": "15:00",
    "departureTime": "15:10"
  }
]
```

#### GET /buses
Alias for /buses/search

#### GET /search-buses
Alias for /buses/search

---

### 📕 Booking Endpoints (Protected)

#### POST /bookings
Create a new booking.
```
Headers: Authorization: Bearer {token}
Body: {
  "busId": "bus123",
  "routeId": "route1",
  "boardingPointId": "bp1",
  "droppingPointId": "dp1",
  "seats": ["1A", "1B"],
  "passengers": [
    {
      "name": "John Doe",
      "age": 30,
      "gender": "M",
      "mobileNumber": "+919876543210",
      "email": "john@example.com"
    }
  ],
  "totalFare": 1000,
  "journeyDate": "2026-03-20"
}
Response: {
  "bookingId": "bk123",
  "userId": "user1",
  "busId": "bus123",
  "seats": ["1A", "1B"],
  "totalFare": 1000,
  "status": "confirmed",
  "bookingDate": "2026-03-19T10:30:00Z",
  "journeyDate": "2026-03-20"
}
```

#### GET /bookings
Get all bookings for current user.
```
Headers: Authorization: Bearer {token}
Response: {
  "bookings": [
    {
      "bookingId": "bk123",
      "busId": "bus123",
      "busNumber": "ABC-123",
      "operatorName": "TravelCorp",
      "status": "confirmed",
      "source": "Hyderabad",
      "destination": "Bengaluru",
      "departureTime": "15:30",
      "journeyDate": "2026-03-20",
      "totalFare": 1000
    }
  ]
}
```

#### GET /bookings/:bookingId
Get details of a specific booking.
```
Response: {
  "bookingId": "bk123",
  "userId": "user1",
  "busId": "bus123",
  "passengers": [...],
  "seats": ["1A", "1B"],
  "totalFare": 1000,
  "status": "confirmed",
  "ticketUrl": "https://..."
}
```

#### POST /bookings/cancel
Cancel a booking.
```
Headers: Authorization: Bearer {token}
Body: {
  "bookingId": "bk123"
}
Response: {
  "bookingId": "bk123",
  "status": "cancelled",
  "refundAmount": 950,
  "cancellationCharge": 50
}
```

#### GET /bookings/:bookingId/ticket
Get ticket for a booking.
```
Headers: Authorization: Bearer {token}
Response: {
  "bookingId": "bk123",
  "ticketNumber": "TSRTC-20260319-001",
  "qrCode": "data:image/png;base64,...",
  "passengers": [...],
  "journeyDetails": {...}
}
```

---

### 💳 Payment Endpoints (Protected)

#### POST /payments/initiate
Initiate a payment for a booking.
```
Headers: Authorization: Bearer {token}
Body: {
  "bookingId": "bk123",
  "amount": 1000,
  "paymentMethod": "razorpay" | "upi" | "wallet"
}
Response: {
  "paymentId": "pay123",
  "orderId": "order123",
  "amount": 1000,
  "currency": "INR",
  "status": "pending",
  "razorpay_order_id": "order_...",
  "razorpay_key": "key_..."
}
```

#### POST /payments/verify
Verify and confirm a payment.
```
Headers: Authorization: Bearer {token}
Body: {
  "bookingId": "bk123",
  "paymentId": "pay123",
  "razorpay_payment_id": "pay_...",
  "razorpay_order_id": "order_...",
  "razorpay_signature": "sig_..."
}
Response: {
  "bookingId": "bk123",
  "paymentId": "pay123",
  "status": "success",
  "message": "Payment verified and booking confirmed"
}
```

#### POST /payments/webhook
Razorpay webhook for asynchronous payment updates.
```
Headers: x-razorpay-signature: sig_...
Body: Razorpay webhook payload (raw JSON)
Response: { "status": "ok" }
```

#### GET /payments/history
Get payment history for user.
```
Headers: Authorization: Bearer {token}
Response: [
  {
    "paymentId": "pay123",
    "bookingId": "bk123",
    "amount": 1000,
    "status": "success",
    "paymentMethod": "razorpay",
    "transactionDate": "2026-03-19T10:30:00Z"
  }
]
```

---

### 💰 Wallet Endpoints (Protected)

#### GET /wallet/balance
Get wallet balance for current user.
```
Headers: Authorization: Bearer {token}
Response: {
  "walletId": "wallet1",
  "balance": 2500.00,
  "currency": "INR",
  "lastUpdated": "2026-03-19T10:30:00Z"
}
```

#### GET /wallet/transactions
Get wallet transaction history.
```
Headers: Authorization: Bearer {token}
Response: [
  {
    "transactionId": "txn1",
    "type": "credit" | "debit",
    "amount": 500,
    "description": "Booking refund",
    "transactionDate": "2026-03-19T10:30:00Z"
  }
]
```

#### POST /wallet/add-funds
Add funds to wallet.
```
Headers: Authorization: Bearer {token}
Body: {
  "amount": 1000,
  "paymentMethod": "razorpay"
}
Response: {
  "walletId": "wallet1",
  "newBalance": 3500,
  "transactionId": "txn123"
}
```

#### POST /wallet/refund
Process a refund to wallet.
```
Headers: Authorization: Bearer {token}
Body: {
  "bookingId": "bk123"
}
Response: {
  "refundAmount": 950,
  "walletBalance": 3450,
  "transactionId": "txn456"
}
```

---

### 📍 Tracking Endpoints

#### GET /tracking/bus/:busId
Get real-time location of a bus.
```
Response: {
  "busId": "bus123",
  "busNumber": "ABC-123",
  "latitude": 17.3850,
  "longitude": 78.4867,
  "speed": 65,
  "heading": 45,
  "lastUpdated": "2026-03-19T10:30:00Z",
  "nextStop": {
    "stopName": "Kotak Mahindra",
    "eta": "10:45"
  }
}
```

#### GET /tracking/booking/:bookingId (Protected)
Track a specific booking's journey.
```
Headers: Authorization: Bearer {token}
Response: {
  "bookingId": "bk123",
  "currentLocation": { "latitude": 17.3850, "longitude": 78.4867 },
  "journey": [
    {
      "stopName": "Starting Point",
      "latitude": 17.3850,
      "longitude": 78.4867,
      "scheduledTime": "15:30",
      "arrivalTime": "15:28",
      "status": "completed"
    }
  ],
  "nextStop": { "stopName": "...", "eta": "..." }
}
```

#### POST /tracking/update (Admin/Driver)
Update bus location.
```
Headers: Authorization: Bearer {token}
Body: {
  "busId": "bus123",
  "latitude": 17.3850,
  "longitude": 78.4867,
  "speed": 65,
  "heading": 45
}
Response: { "status": "ok", "message": "Location updated" }
```

#### WebSocket: /socket.io
Real-time tracking via Socket.IO
```
Client emits:
  - 'join_bus_tracking' with busId

Server broadcasts:
  - 'tracking_update' with location payload
```

---

### 🧠 Journey Intelligence Endpoints

#### GET /journey-intelligence/:scheduleId
Get intelligent occupancy, assurance, and allocation insights for a schedule.
```
Query Parameters:
  - seatCount?: number (default: 1)
  - distanceKm?: number
  - isFreeTravel?: boolean

Response: {
  "scheduleId": "sch123",
  "route": {
    "source": "Hyderabad",
    "destination": "Warangal",
    "distanceKm": 150
  },
  "seatUtilization": {
    "totalSeats": 40,
    "bookedSeats": 24,
    "lockedSeats": 3,
    "availableSeats": 13,
    "currentUtilizationPercent": 67.5,
    "predictedUtilizationPercent30m": 72.5
  },
  "journeyAssurance": {
    "code": "seat_confirmed",
    "label": "Seat Confirmed",
    "confidencePercent": 88,
    "message": "Seats are available with low risk of sell-out."
  },
  "crowdIndicator": {
    "level": "medium",
    "label": "Moderate crowd expected",
    "score": 73
  },
  "smartSeatAllocation": {
    "travelClass": "long",
    "priorityScore": 92,
    "recommendation": "Assign from long-distance reserve for better journey comfort."
  }
}
```

---

### 🚨 Emergency Endpoints (Protected)

#### POST /emergency/sos
Trigger SOS alert for control-room and passenger acknowledgment.
```
Headers: Authorization: Bearer {token}
Body: {
  "scheduleId": "sch123",
  "busId": "bus123",
  "latitude": 17.3850,
  "longitude": 78.4867,
  "message": "Emergency support required from passenger.",
  "severity": "high"
}
Response: {
  "alertId": "alert123",
  "status": "open",
  "controlRoomMessage": "SOS from user ...",
  "createdAt": "2026-03-22T10:00:00.000Z"
}
```

---

### ⏳ Waitlist Endpoints (Protected)

#### POST /waitlist/join
Join waitlist queue for seat opportunity notifications.
```
Headers: Authorization: Bearer {token}
Body: {
  "scheduleId": "sch123",
  "requestedSeatCount": 2,
  "distanceKm": 95,
  "isFreeTravel": false
}
Response: {
  "waitlistId": "wl123",
  "status": "waiting",
  "alreadyJoined": false,
  "joinedAt": "2026-03-22T10:00:00.000Z"
}
```

#### GET /waitlist/:scheduleId
List active waitlist entries for a schedule.
```
Headers: Authorization: Bearer {token}
Response: {
  "entries": [
    {
      "id": "wl123",
      "user_id": "usr123",
      "requested_seat_count": 1,
      "distance_km": 120,
      "status": "waiting",
      "created_at": "2026-03-22T10:00:00.000Z"
    }
  ]
}
```

#### POST /waitlist/:scheduleId/process
Process waitlist queue by smart seat suggestion + temporary lock + notification.
```
Headers: Authorization: Bearer {token}
Response: {
  "processedCount": 1,
  "processed": [
    {
      "waitlistId": "wl123",
      "userId": "usr123",
      "seats": ["L1", "L2"]
    }
  ]
}
```

---

### 📦 Parcel Endpoints

#### POST /parcel/create (Protected)
Create a parcel booking.
```
Headers: Authorization: Bearer {token}
Body: {
  "recipientName": "Jane Doe",
  "recipientPhone": "+919876543210",
  "weight": 2.5,
  "dimensions": { "length": 20, "width": 15, "height": 10 },
  "sourceCity": "Hyderabad",
  "destinationCity": "Bengaluru",
  "estimatedDeliveryDate": "2026-03-21"
}
Response: {
  "parcelId": "par123",
  "trackingNumber": "TSRTC-PAR-123456",
  "status": "booked",
  "estimatedDelivery": "2026-03-21"
}
```

#### GET /parcel/:parcelId
Track a parcel.
```
Response: {
  "parcelId": "par123",
  "trackingNumber": "TSRTC-PAR-123456",
  "status": "in_transit",
  "currentLocation": { "city": "Bengaluru", "latitude": 12.9716, "longitude": 77.5946 },
  "estimatedDelivery": "2026-03-21T18:00:00Z",
  "events": [
    {
      "event": "picked_up",
      "location": "Hyderabad",
      "timestamp": "2026-03-20T10:00:00Z"
    }
  ]
}
```

---

### 🏨 Mobility Hub Endpoints

#### GET /hub/promotions
Get available promotions.
```
Response: [
  {
    "promotionId": "promo1",
    "title": "Weekend Special",
    "description": "20% off on all bookings",
    "code": "WEEKEND20",
    "discount": 20,
    "validTill": "2026-03-31"
  }
]
```

#### GET /hub/hotels
Get hotel partnerships.
```
Response: [
  {
    "hotelId": "hotel1",
    "name": "Hotel Grand Court",
    "city": "Bengaluru",
    "rating": 4.5,
    "pricePerNight": 2500,
    "partnerId": "op1"
  }
]
```

#### GET /promotions
Alias for /hub/promotions

#### GET /hotels
Alias for /hub/hotels

---

### 👤 Admin Endpoints (Protected - Admin Role)

#### POST /admin/login
Admin login.
```
Body: {
  "email": "admin@example.com",
  "password": "admin_password"
}
Response: {
  "adminId": "admin1",
  "email": "admin@example.com",
  "token": "jwt_token",
  "role": "admin"
}
```

#### GET /admin/dashboard
Get admin dashboard statistics.
```
Headers: Authorization: Bearer {token}
Response: {
  "totalBookings": 1500,
  "totalRevenue": 750000,
  "activeUsers": 5000,
  "activeBuses": 45,
  "totalOperators": 8,
  "recentBookings": [...],
  "topRoutes": [...]
}
```

#### GET /admin/buses
Get all buses for management.
```
Response: [
  {
    "busId": "bus123",
    "busNumber": "ABC-123",
    "operatorId": "op1",
    "busType": "AC Sleeper",
    "status": "active"
  }
]
```

#### POST /admin/buses
Add a new bus.
```
Body: {
  "busNumber": "ABC-456",
  "operatorId": "op1",
  "busType": "AC Sleeper",
  "capacity": 42,
  "amenities": ["WiFi", "AC"]
}
Response: { "busId": "bus124", ... }
```

#### GET /admin/bookings
Get all bookings.
```
Response: [
  {
    "bookingId": "bk123",
    "userId": "user1",
    "busId": "bus123",
    "status": "confirmed",
    "totalFare": 1000,
    "bookingDate": "2026-03-19T10:30:00Z"
  }
]
```

#### GET /admin/revenue
Get revenue analytics.
```
Response: {
  "totalRevenue": 750000,
  "byRoute": [...],
  "byOperator": [...],
  "dailyRevenue": [...]
}
```

#### GET /admin/emergency/active
Get currently open SOS/emergency alerts for control room monitoring.
```
Headers: Authorization: Bearer {token}
Response: {
  "alerts": [
    {
      "alert_id": "alert123",
      "user_id": "user123",
      "user_name": "Passenger Name",
      "schedule_id": "sch123",
      "bus_id": "bus123",
      "severity": "high",
      "message": "Emergency support required from passenger.",
      "latitude": 17.3850,
      "longitude": 78.4867,
      "status": "open",
      "created_at": "2026-03-22T10:00:00.000Z"
    }
  ]
}
```

#### GET /admin/waitlist/overview
Get current waitlist queue summary and active entries.
```
Headers: Authorization: Bearer {token}
Response: {
  "summary": {
    "waitingCount": 14,
    "notifiedCount": 3
  },
  "entries": [
    {
      "id": "wl123",
      "schedule_id": "sch123",
      "user_id": "user123",
      "user_name": "Passenger Name",
      "requested_seat_count": 2,
      "distance_km": 95,
      "is_free_travel": false,
      "status": "waiting",
      "notified_at": null,
      "expires_at": null,
      "created_at": "2026-03-22T10:00:00.000Z"
    }
  ]
}
```

#### POST /admin/emergency/:alertId/resolve
Resolve an active SOS alert from admin control room.
```
Headers: Authorization: Bearer {token}
Body: {
  "reason": "resolved_from_dashboard"
}
Response: {
  "resolved": true,
  "reason": "resolved_from_dashboard",
  "alert": {
    "id": "alert123",
    "status": "resolved",
    "resolved_at": "2026-03-22T10:30:00.000Z"
  }
}
```

#### POST /admin/waitlist/:scheduleId/process
Trigger waitlist processing for a specific schedule.
```
Headers: Authorization: Bearer {token}
Response: {
  "scheduleId": "sch123",
  "processedCount": 2,
  "processed": [
    {
      "waitlistId": "wl123",
      "userId": "user123",
      "seats": ["L1", "L2"]
    }
  ]
}
```

---

### 🚌 Operator Endpoints (Protected - Operator Role)

#### POST /operator/login
Operator login.
```
Body: {
  "email": "operator@example.com",
  "password": "operator_password"
}
Response: {
  "operatorId": "op1",
  "operatorName": "TravelCorp",
  "token": "jwt_token"
}
```

#### GET /operator/dashboard
Get operator dashboard.
```
Response: {
  "operatorId": "op1",
  "totalBuses": 15,
  "totalRoutes": 8,
  "totalBookings": 450,
  "revenue": 225000,
  "activeBuses": 12
}
```

#### GET /operator/buses
Get operator's buses.
```
Response: [
  {
    "busId": "bus123",
    "busNumber": "ABC-123",
    "capacity": 42,
    "status": "active",
    "currentLocation": { "latitude": 17.3850, "longitude": 78.4867 }
  }
]
```

#### POST /operator/buses
Add a bus as operator.
```
Body: {
  "busNumber": "ABC-456",
  "busType": "AC Sleeper",
  "capacity": 42
}
Response: { "busId": "bus124", ... }
```

---

### 🚕 Driver Endpoints (Protected - Driver Role)

#### GET /driver/trips
Get driver's trips.
```
Response: [
  {
    "tripId": "trip1",
    "busId": "bus123",
    "route": "Hyderabad - Bengaluru",
    "departureTime": "15:30",
    "estimatedArrivalTime": "22:45",
    "status": "in_progress",
    "passengers": 35
  }
]
```

#### GET /driver/current-trip
Get current active trip.
```
Response: {
  "tripId": "trip1",
  "busId": "bus123",
  "route": "Hyderabad - Bengaluru",
  "currentStop": { "name": "Kotak Mahindra", "latitude": 17.3850, "longitude": 78.4867 },
  "nextStop": { "name": "Raheja", "eta": "10:45" },
  "passengers": 35,
  "completedStops": 3,
  "totalStops": 8
}
```

#### POST /driver/status
Update driver status.
```
Body: {
  "status": "on_duty" | "off_duty" | "on_break",
  "latitude": 17.3850,
  "longitude": 78.4867
}
Response: { "status": "ok", "driverStatus": "on_duty" }
```

---

### 💺 Seat Endpoints

#### GET /seats/bus/:busId
Get seat layout and availability.
```
Response: [
  {
    "seatId": "seat1",
    "seatNumber": "1A",
    "status": "available",
    "seatType": "window",
    "fare": 500
  }
]
```

#### POST /seats/reserve (Protected)
Reserve a specific seat.
```
Headers: Authorization: Bearer {token}
Body: {
  "busId": "bus123",
  "seatId": "seat1",
  "journeyDate": "2026-03-20"
}
Response: {
  "seatId": "seat1",
  "status": "reserved",
  "reservationId": "res123"
}
```

#### POST /seats/release
Release a reserved seat.
```
Headers: Authorization: Bearer {token}
Body: {
  "reservationId": "res123"
}
Response: { "status": "ok", "message": "Seat released" }
```

#### POST /seats/suggest (Protected)
Get smart seat recommendations based on travel distance and seat demand.
```
Headers: Authorization: Bearer {token}
Body: {
  "scheduleId": "sch123",
  "seatCount": 2,
  "distanceKm": 120,
  "isFreeTravel": false
}
Response: {
  "recommendedSeats": ["L1", "L2"],
  "strategy": "long_distance_priority",
  "travelClass": "long",
  "availableSeats": 18
}
```

#### POST /seats/release-expired/:scheduleId (Protected)
Release expired seat locks and return number of seats unlocked.
```
Headers: Authorization: Bearer {token}
Response: {
  "releasedSeats": 3
}
```

---

## 🗄️ DATABASE SCHEMA

### Core Tables

#### users
```sql
CREATE TABLE users (
  id UUID PRIMARY KEY,
  phone VARCHAR(20),
  phone_number VARCHAR(20) UNIQUE,
  email VARCHAR(255) UNIQUE,
  full_name VARCHAR(255),
  name VARCHAR(255),
  username VARCHAR(255) UNIQUE,
  password_hash VARCHAR(255),
  google_sub VARCHAR(255) UNIQUE,
  google_id VARCHAR(255),
  auth_provider VARCHAR(50), -- phone_otp, password, google
  last_login TIMESTAMP,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);
```

#### buses
```sql
CREATE TABLE buses (
  id UUID PRIMARY KEY,
  operator_id UUID REFERENCES operators(id),
  bus_number VARCHAR(50) UNIQUE,
  bus_type VARCHAR(50), -- AC Sleeper, AC Seater, Non-AC
  capacity INTEGER,
  amenities TEXT[], -- WiFi, AC, Pillows, etc.
  driver_id UUID REFERENCES drivers(id),
  current_latitude NUMERIC,
  current_longitude NUMERIC,
  current_status VARCHAR(50), -- idle, on_route, maintenance
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);
```

#### routes
```sql
CREATE TABLE routes (
  id UUID PRIMARY KEY,
  source VARCHAR(100),
  destination VARCHAR(100),
  distance NUMERIC,
  duration_hours NUMERIC,
  base_price NUMERIC,
  created_at TIMESTAMP DEFAULT NOW()
);
```

#### stops
```sql
CREATE TABLE stops (
  id UUID PRIMARY KEY,
  route_id UUID REFERENCES routes(id),
  stop_name VARCHAR(255),
  latitude NUMERIC,
  longitude NUMERIC,
  sequence INTEGER,
  arrival_time TIME,
  departure_time TIME,
  created_at TIMESTAMP DEFAULT NOW()
);
```

#### bookings
```sql
CREATE TABLE bookings (
  id UUID PRIMARY KEY,
  user_id UUID REFERENCES users(id),
  bus_id UUID REFERENCES buses(id),
  route_id UUID REFERENCES routes(id),
  boarding_point_id UUID REFERENCES stops(id),
  dropping_point_id UUID REFERENCES stops(id),
  seats TEXT[], -- ['1A', '1B']
  passengers JSONB, -- passenger details
  total_fare NUMERIC,
  status VARCHAR(50), -- pending, confirmed, cancelled
  booking_date TIMESTAMP DEFAULT NOW(),
  journey_date DATE,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);
```

#### payments
```sql
CREATE TABLE payments (
  id UUID PRIMARY KEY,
  booking_id UUID REFERENCES bookings(id),
  amount NUMERIC,
  status VARCHAR(50), -- pending, success, failed
  payment_method VARCHAR(50), -- razorpay, upi, wallet
  razorpay_order_id VARCHAR(255),
  razorpay_payment_id VARCHAR(255),
  transaction_date TIMESTAMP DEFAULT NOW(),
  created_at TIMESTAMP DEFAULT NOW()
);
```

#### wallet
```sql
CREATE TABLE wallet (
  id UUID PRIMARY KEY,
  user_id UUID REFERENCES users(id) UNIQUE,
  balance NUMERIC DEFAULT 0,
  currency VARCHAR(10) DEFAULT 'INR',
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);
```

#### seats
```sql
CREATE TABLE seats (
  id UUID PRIMARY KEY,
  bus_id UUID REFERENCES buses(id),
  seat_number VARCHAR(10),
  status VARCHAR(50), -- available, booked, blocked
  seat_type VARCHAR(50), -- window, aisle, middle
  fare NUMERIC,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);
```

#### tracking_data
```sql
CREATE TABLE tracking_data (
  id UUID PRIMARY KEY,
  bus_id UUID REFERENCES buses(id),
  latitude NUMERIC,
  longitude NUMERIC,
  speed NUMERIC,
  heading NUMERIC,
  recorded_at TIMESTAMP DEFAULT NOW()
);
```

#### parcels
```sql
CREATE TABLE parcels (
  id UUID PRIMARY KEY,
  sender_id UUID REFERENCES users(id),
  recipient_id UUID REFERENCES users(id),
  weight NUMERIC,
  dimensions JSONB, -- {length, width, height}
  tracking_number VARCHAR(255) UNIQUE,
  status VARCHAR(50), -- booked, in_transit, delivered
  source_city VARCHAR(100),
  destination_city VARCHAR(100),
  estimated_delivery DATE,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);
```

#### otp
```sql
CREATE TABLE otp (
  id UUID PRIMARY KEY,
  phone VARCHAR(20),
  otp_value VARCHAR(10),
  expiry_time TIMESTAMP,
  is_used BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT NOW()
);
```

#### emergency_alerts
```sql
CREATE TABLE emergency_alerts (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id),
  schedule_id UUID REFERENCES schedules(id),
  bus_id UUID REFERENCES buses(id),
  severity VARCHAR(20) DEFAULT 'high',
  message TEXT,
  latitude NUMERIC(10,7),
  longitude NUMERIC(10,7),
  status VARCHAR(20) DEFAULT 'open',
  created_at TIMESTAMP DEFAULT NOW(),
  resolved_at TIMESTAMP
);
```

#### seat_waitlist
```sql
CREATE TABLE seat_waitlist (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  schedule_id UUID REFERENCES schedules(id) ON DELETE CASCADE,
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  requested_seat_count INT NOT NULL DEFAULT 1,
  distance_km NUMERIC(8,2) DEFAULT 0,
  is_free_travel BOOLEAN DEFAULT FALSE,
  status VARCHAR(20) NOT NULL DEFAULT 'waiting',
  notified_at TIMESTAMP,
  expires_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);
```

---

## 🏗️ ARCHITECTURE OVERVIEW

### Layered Architecture

```
┌─────────────────────────────────────┐
│         Routes (API Contracts)       │
│  authRoutes, busRoutes, etc.        │
└────────────────┬────────────────────┘
                 │
┌─────────────────▼────────────────────┐
│      Controllers (Orchestration)      │
│  authController, busController, etc.  │
└────────────────┬────────────────────┘
                 │
┌─────────────────▼────────────────────┐
│    Services (Domain Business Logic)   │
│  authService, bookingService, etc.    │
└────────────────┬────────────────────┘
                 │
┌─────────────────▼────────────────────┐
│     Models (SQL Query Layer)          │
│  userModel, bookingModel, etc.        │
└────────────────┬────────────────────┘
                 │
┌─────────────────▼────────────────────┐
│       Database (PostgreSQL)           │
│  users, bookings, buses, etc.         │
└─────────────────────────────────────┘
```

### Key Business Flows

#### 1. Booking Flow
```
Search Buses → Select Bus → Verify Seats → 
Create Booking (payment_pending) → Lock Seats → 
Initiate Payment → Verify Payment → 
Mark Booking Confirmed → Generate Ticket → Send Notification
```

#### 2. Payment Flow
```
User initiates Payment → Create Razorpay Order → 
Return Order Details → User Completes Payment →
Razorpay sends Webhook → Verify Signature →
Update Payment Status → Update Booking Status
```

#### 3. Tracking Flow
```
GPS Device sends Location → API stores in DB →
Socket Server receives update → 
Broadcasts to connected clients (WebSocket) →
Frontend updates bus marker on map
```

#### 4. Real-time Notifications
```
Event triggered (booking confirmed, delay, etc.) →
Find User FCM Token → Send Firebase Notification →
Mobile App receives notification → Display alert
```

### Scalability Considerations

**Current Implementation:**
- Single Node.js server with Express
- PostgreSQL with no optimization
- In-memory OTP storage
- Synchronous operations

**Future Optimizations:**
- Add Redis for session/OTP caching
- Implement background job queue (Bull, SQS)
- Database replication and read replicas
- Microservices architecture by domain
- Rate limiting and caching layers
- CDN for static assets
- Database partitioning for large tables

---

## 🔐 Security Measures

1. **Authentication:** JWT tokens with 7-day expiration
2. **Password Security:** bcryptjs hashing (10 salt rounds)
3. **API Security:**
   - CORS configuration
   - Helmet for security headers
   - Request validation with Joi
   - Rate limiting ready (not yet implemented)
4. **Database Security:**
   - Parameterized queries (prevent SQL injection)
   - User data encryption for sensitive fields
5. **Payment Security:**
   - Razorpay webhook signature verification
   - PCI compliance via Razorpay
6. **OTP Security:**
   - 6-digit OTP with expiration
   - Twilio integration for SMS

---

## 🚀 Deployment

The project includes `render.yaml` for deployment on Render platform.

**Prerequisites:**
- PostgreSQL database
- Environment variables configured
- Node.js 18+ runtime
- Build command: `npm install && npm run migrate`
- Start command: `npm start`

---

**Total Files:** 270+  
**Repository:** https://github.com/Sahithya-Gandhe/TSRTC.git  
**Location:** c:\\Users\\Yakub\\OneDrive\\Documents\\Desktop\\bus app\\TSRTC\\
