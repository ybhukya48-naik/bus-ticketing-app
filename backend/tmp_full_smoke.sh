#!/usr/bin/env bash
set -u

BASE="http://localhost:5050"
U="user$(date +%s)"
P='Pass@123'

curl -s -o /tmp/u_reg.json -w '%{http_code}' -X POST "$BASE/api/auth/register-password" \
  -H 'Content-Type: application/json' \
  -d "{\"username\":\"$U\",\"password\":\"$P\",\"name\":\"Smoke User\",\"email\":\"$U@test.local\",\"phone\":\"9000000001\"}" > /tmp/u_reg_code.txt

curl -s -o /tmp/u_login.json -w '%{http_code}' -X POST "$BASE/api/auth/login-password" \
  -H 'Content-Type: application/json' \
  -d "{\"identifier\":\"$U\",\"password\":\"$P\"}" > /tmp/u_login_code.txt

curl -s -o /tmp/a_login.json -w '%{http_code}' -X POST "$BASE/api/admin/login" \
  -H 'Content-Type: application/json' \
  -d '{"email":"admin@bussapp.com","password":"Admin@123"}' > /tmp/a_login_code.txt

curl -s -o /tmp/search.json -w '%{http_code}' "$BASE/api/buses/search?source=Hyderabad&destination=Warangal&journeyDate=2026-03-20" > /tmp/search_code.txt

USER_TOKEN=$(node -e "const fs=require('fs');const j=JSON.parse(fs.readFileSync('/tmp/u_login.json','utf8'));process.stdout.write(j.token||'')")
ADMIN_TOKEN=$(node -e "const fs=require('fs');const j=JSON.parse(fs.readFileSync('/tmp/a_login.json','utf8'));process.stdout.write(j.token||'')")
SCHEDULE_ID=$(node -e "const fs=require('fs');const j=JSON.parse(fs.readFileSync('/tmp/search.json','utf8'));const b=(j.buses||[])[0]||{};process.stdout.write(String(b.schedule_id||''))")
BUS_ID=$(node -e "const fs=require('fs');const j=JSON.parse(fs.readFileSync('/tmp/search.json','utf8'));const b=(j.buses||[])[0]||{};process.stdout.write(String(b.bus_id||''))")

if [[ -z "$USER_TOKEN" || -z "$ADMIN_TOKEN" || -z "$SCHEDULE_ID" ]]; then
  echo "PREP_FAILED register=$(cat /tmp/u_reg_code.txt) login=$(cat /tmp/u_login_code.txt) admin=$(cat /tmp/a_login_code.txt) search=$(cat /tmp/search_code.txt)"
  exit 1
fi

check() {
  local method="$1"
  local path="$2"
  local auth="${3-}"
  local body="${4-}"
  local tmp="$(mktemp)"
  local code

  if [[ -n "$auth" && -n "$body" ]]; then
    code=$(curl -s -o "$tmp" -w '%{http_code}' -X "$method" "$BASE$path" -H "Content-Type: application/json" -H "Authorization: Bearer $auth" -d "$body")
  elif [[ -n "$auth" ]]; then
    code=$(curl -s -o "$tmp" -w '%{http_code}' -X "$method" "$BASE$path" -H "Authorization: Bearer $auth")
  elif [[ -n "$body" ]]; then
    code=$(curl -s -o "$tmp" -w '%{http_code}' -X "$method" "$BASE$path" -H "Content-Type: application/json" -d "$body")
  else
    code=$(curl -s -o "$tmp" -w '%{http_code}' -X "$method" "$BASE$path")
  fi

  local verdict="OK"
  if [[ "$code" == "500" || "$code" == "502" || "$code" == "503" ]]; then
    verdict="FAIL"
  fi

  local msg
  msg=$(tr -d '\n' < "$tmp" | cut -c1-140)
  printf '%-5s %-40s -> %-3s [%s] %s\n' "$method" "$path" "$code" "$verdict" "$msg"
  rm -f "$tmp"
}

check GET  "/health"
check POST "/api/auth/register" "" '{"name":"App User","email":"appuser@test.local","password":"Pass@123"}'
check POST "/api/auth/login" "" '{"identifier":"appuser@test.local","password":"Pass@123"}'
check POST "/api/auth/register-password" "" "{\"username\":\"$U-2\",\"password\":\"$P\"}"
check POST "/api/auth/login-password" "" "{\"identifier\":\"$U\",\"password\":\"$P\"}"
check POST "/api/auth/send-otp" "" '{"phone":"9000000002"}'
check POST "/api/auth/verify-otp" "" '{"phone":"9000000002","otp":"123456"}'
check POST "/api/auth/google" "" '{"idToken":"dummy"}'
check POST "/api/auth/login-phone" "" '{"phone":"9000000003"}'
check GET  "/api/auth/me" "$USER_TOKEN"

check GET "/api/buses/search?source=Hyderabad&destination=Warangal&journeyDate=2026-03-20"
check GET "/api/buses/cities"
check GET "/api/buses/$SCHEDULE_ID"
check GET "/api/buses/$SCHEDULE_ID/seats"
check GET "/api/buses/$SCHEDULE_ID/boarding"

check GET "/api/bookings/user" "$USER_TOKEN"
check POST "/api/seats/lock" "$USER_TOKEN" "{\"scheduleId\":$SCHEDULE_ID,\"seats\":[\"A1\"]}"
check POST "/api/seats/release" "$USER_TOKEN" "{\"scheduleId\":$SCHEDULE_ID,\"seats\":[\"A1\"]}"

check POST "/api/bookings/create" "$USER_TOKEN" "{\"scheduleId\":$SCHEDULE_ID,\"boardingPointId\":1,\"droppingPointId\":2,\"seats\":[\"A1\"],\"passengers\":[{\"name\":\"Smoke Passenger\",\"age\":28,\"gender\":\"male\"}],\"totalFare\":250}"

LATEST_BOOKING=$(node -e "const fs=require('fs');const https=require('http');const req=https.request('$BASE/api/bookings/user',{headers:{Authorization:'Bearer $USER_TOKEN'}},res=>{let d='';res.on('data',c=>d+=c);res.on('end',()=>{try{const j=JSON.parse(d);const b=(j.bookings||[])[0]||{};process.stdout.write(String(b.booking_id||''));}catch{}})});req.end();")

if [[ -n "$LATEST_BOOKING" ]]; then
  check GET "/api/bookings/$LATEST_BOOKING/ticket" "$USER_TOKEN"
  check GET "/api/bookings/scan/$LATEST_BOOKING"
  check POST "/api/payments/initiate" "$USER_TOKEN" "{\"bookingId\":\"$LATEST_BOOKING\",\"amount\":250,\"upiId\":\"test@upi\"}"
  check POST "/api/payments/verify" "$USER_TOKEN" "{\"bookingId\":\"$LATEST_BOOKING\",\"paymentStatus\":\"success\",\"providerPaymentId\":\"pay_test_1\"}"
  check POST "/api/bookings/cancel" "$USER_TOKEN" "{\"bookingId\":\"$LATEST_BOOKING\"}"
else
  echo "Skipping booking-dependent endpoints because booking was not created"
fi

check POST "/api/payments/webhook" "" '{"event":"test"}'

check GET  "/api/wallet/balance" "$USER_TOKEN"
check GET  "/api/wallet/history" "$USER_TOKEN"
check POST "/api/wallet/transfer" "$USER_TOKEN" '{"amount":10,"description":"smoke"}'

check GET  "/api/tracking/live"
check GET  "/api/tracking/bus/$BUS_ID"
check GET  "/api/tracking/bus/$BUS_ID/route"
check GET  "/api/tracking/$BUS_ID/stops"
check POST "/api/tracking/update" "" "{\"busId\":$BUS_ID,\"latitude\":17.385,\"longitude\":78.4867,\"speed\":50}"

check GET  "/api/admin/dashboard" "$ADMIN_TOKEN"
check GET  "/api/admin/bookings" "$ADMIN_TOKEN"
check GET  "/api/admin/revenue" "$ADMIN_TOKEN"
check GET  "/api/admin/tracking/live" "$ADMIN_TOKEN"
check GET  "/api/admin/manage/buses" "$ADMIN_TOKEN"
check GET  "/api/admin/manage/routes" "$ADMIN_TOKEN"
check POST "/api/admin/refunds" "$ADMIN_TOKEN" '{"bookingId":"fake-booking","amount":50}'

check POST "/api/operator/login" "" '{"name":"Transitra"}'
check GET  "/api/operator/buses"
check GET  "/api/operator/routes"
check GET  "/api/operator/schedules"
check GET  "/api/operator/bookings"
check POST "/api/operator/buses" "" '{"operatorId":1,"busNumber":"TS09AB1234","busType":"Express","amenities":["Charging"],"seatLayout":{"rows":11,"cols":4}}'
check POST "/api/operator/routes" "" '{"sourceCity":"City A","destinationCity":"City B","distanceKm":123}'
check POST "/api/operator/schedules" "" '{"busId":1,"routeId":1,"departureTime":"2026-03-20T08:00:00.000Z","arrivalTime":"2026-03-20T12:00:00.000Z","baseFare":250}'

check POST "/api/driver/location" "" "{\"busId\":$BUS_ID,\"lat\":17.385,\"lng\":78.4867}"
check POST "/api/transport/tgsrtc/sync-routes" "" '{}'
check GET  "/api/transport/tgsrtc/tracking"
