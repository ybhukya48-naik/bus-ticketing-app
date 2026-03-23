# Authentication Bugs Fixed - Test Guide

## 🔧 Critical Bugs Fixed

### 1. **Missing Phone Duplicate Validation**
- **Issue**: Users could register with the same phone number multiple times
- **Solution**: Added check for duplicate phone before registration
- **File**: `backend/services/authService.js` (registerWithPassword)

### 2. **Email Format Not Validated**
- **Issue**: Invalid emails could be registered
- **Solution**: Added regex validation for email format
- **File**: `backend/services/authService.js` (registerWithPassword)

### 3. **Phone Number Not Validated**
- **Issue**: Phone numbers like "abc" could be stored
- **Solution**: Validate minimum 10 digits in phone number
- **File**: `backend/services/authService.js` (registerWithPassword)

### 4. **Missing Phone_hash in RETURNING Clause**
- **Issue**: User creation didn't include password_hash in response
- **Solution**: Added password_hash to RETURNING clause (for login verification)
- **File**: `backend/models/userModel.js` (createPasswordUser)

### 5. **Database Constraint Violation Errors Not Handled**
- **Issue**: Duplicate entries caused unclear database errors
- **Solution**: Catch PostgreSQL unique constraint violations and return proper 409 errors
- **File**: `backend/models/userModel.js` (createPasswordUser)

### 6. **Poor Error Messages for Login**
- **Issue**: Generic "Invalid credentials" didn't help users
- **Solution**: Added specific error messages:
  - "User not found" - user doesn't exist
  - "This account doesn't have a password" - OTP-created account trying password login
  - "Invalid credentials" - wrong password
- **File**: `backend/services/authService.js` (loginWithPassword)

---

## ✅ What's Now Fixed

| Issue | Before | After |
|-------|--------|-------|
| **Duplicate phone registration** | ❌ Allowed | ✅ Blocked with error |
| **Invalid email storage** | ❌ Allowed | ✅ Validated |
| **Phone format validation** | ❌ None | ✅ Min 10 digits |
| **Database errors** | ❌ Cryptic messages | ✅ Clear 409 errors |
| **Password login errors** | ❌ Generic message | ✅ Specific guidance |
| **Account creation for OTP users** | ❌ Can't login with password | ✅ Clear error: "Use OTP instead" |

---

## 🧪 Testing the Fixes

### Test 1: Duplicate Phone Registration
```bash
# First registration - should succeed
curl -X POST http://localhost:5050/api/auth/register-password \
  -H "Content-Type: application/json" \
  -d '{
    "username":"user1",
    "password":"Test@123",
    "phoneNumber":"+919876543210",
    "email":"user1@example.com",
    "name":"User One"
  }'

# Second registration with SAME phone - should fail with 409
curl -X POST http://localhost:5050/api/auth/register-password \
  -H "Content-Type: application/json" \
  -d '{
    "username":"user2",
    "password":"Test@123",
    "phoneNumber":"+919876543210",
    "email":"user2@example.com",
    "name":"User Two"
  }'

# Expected response:
# {
#   "message": "Phone number already registered"
# }
```

### Test 2: Email Validation
```bash
# Invalid email - should fail with 400
curl -X POST http://localhost:5050/api/auth/register-password \
  -H "Content-Type: application/json" \
  -d '{
    "username":"testuser",
    "password":"Test@123",
    "phoneNumber":"+919876543211",
    "email":"invalid.email",
    "name":"Test User"
  }'

# Expected response:
# {
#   "message": "Please provide a valid email address"
# }
```

### Test 3: Phone Format Validation
```bash
# Phone with less than 10 digits - should fail
curl -X POST http://localhost:5050/api/auth/register-password \
  -H "Content-Type: application/json" \
  -d '{
    "username":"testuser",
    "password":"Test@123",
    "phoneNumber":"9876",
    "email":"test@example.com",
    "name":"Test User"
  }'

# Expected response:
# {
#   "message": "Phone number must have at least 10 digits"
# }
```

### Test 4: Successful Registration and Login
```bash
# Step 1: Register new account
curl -X POST http://localhost:5050/api/auth/register-password \
  -H "Content-Type: application/json" \
  -d '{
    "username":"testuser",
    "password":"Password123",
    "phoneNumber":"+919876543212",
    "email":"test@example.com",
    "name":"Test User"
  }'

# Expected: 201 with token and user data
# {
#   "user": {
#     "id": "...",
#     "name": "Test User",
#     "email": "test@example.com",
#     "phoneNumber": "+919876543212",
#     "username": "testuser"
#   },
#   "token": "eyJhbGc..."
# }

# Step 2: Login with correct password
curl -X POST http://localhost:5050/api/auth/login-password \
  -H "Content-Type: application/json" \
  -d '{
    "identifier":"testuser",
    "password":"Password123"
  }'

# Expected: 200 with token
```

### Test 5: Wrong Password Error
```bash
# Login with wrong password
curl -X POST http://localhost:5050/api/auth/login-password \
  -H "Content-Type: application/json" \
  -d '{
    "identifier":"testuser",
    "password":"WrongPassword"
  }'

# Expected response:
# {
#   "message": "Invalid credentials. Please check your password."
# }
```

### Test 6: Non-existent User
```bash
# Try to login user that doesn't exist
curl -X POST http://localhost:5050/api/auth/login-password \
  -H "Content-Type: application/json" \
  -d '{
    "identifier":"nonexistentuser",
    "password":"Password123"
  }'

# Expected response:
# {
#   "message": "User not found. Please register first."
# }
```

---

## 📱 Frontend Test Steps

1. **Open** http://localhost:8103

2. **Test Password Registration** (Mode 2 - Password tab):
   - Click "Create account"
   - Fill all fields:
     - Full Name: Test User
     - Username: testuser123
     - Email: testuser@example.com
     - Password: SecurePass123
     - Mobile: +919876543212
   - Click "Create Account"
   - ✅ Should see success message

3. **Test Password Login**:
   - Switch back to "Login" in Password tab
   - Email/Username: testuser123
   - Password: SecurePass123
   - Click "Login"
   - ✅ Should log in successfully

4. **Test Wrong Password**:
   - Email/Username: testuser123
   - Password: WrongPassword
   - Click "Login"
   - ✅ Should show "Invalid credentials"

5. **Test Duplicate Registration**:
   - Try registering with same phone number
   - ✅ Should show "Phone number already registered"

---

## 🔄 Migration Notes

**No database migrations needed!** The fixes only:
- Add validation at the application level
- Add error handling for existing database constraints
- Improve error messages

The database schema already had the UNIQUE constraints in place.

---

## 🚀 Deployment Checklist

- ✅ Restart backend: `npm run dev`
- ✅ Test with curl commands above
- ✅ Test frontend registration and login
- ✅ Monitor logs for any errors
- ✅ Clear browser cache if needed

---

## 📝 Error Messages Users Will See

### Registration Errors
| Issue | Message |
|-------|---------|
| Missing field | "Username, mobile number and password (min 6 chars) are required" |
| Invalid email | "Please provide a valid email address" |
| Short phone | "Phone number must have at least 10 digits" |
| Duplicate username | "Username already exists" |
| Duplicate phone | "Phone number already registered" |
| Duplicate email | "Email already registered" |

### Login Errors
| Issue | Message |
|-------|---------|
| Missing fields | "Email/username and password are required" |
| User doesn't exist | "User not found. Please register first." |
| No password set | "This account does not have a password set. Use OTP or Google login instead." |
| Wrong password | "Invalid credentials. Please check your password." |

---

## 🔍 How to Verify the Fixes

### Backend Logs
When running `npm run dev`, look for:
- Migration messages: "Migrations completed successfully"
- Server message: "Backend running on port 5050"

### Database Verification
```sql
-- Connect to PostgreSQL
psql -U postgres -d bussapp

-- Check a registered user
SELECT id, username, email, phone_number, password_hash, auth_provider 
FROM users 
WHERE username = 'testuser';

-- Should show:
-- - password_hash is bcrypt (starts with $2a$ or $2b$)
-- - auth_provider is 'password'
```

---

## 🐛 If Issues Persist

1. **"Port already in use"** - Kill old backend process
   ```bash
   # Windows: Find and kill process on port 5050
   netstat -ano | findstr :5050
   taskkill /PID <PID> /F
   ```

2. **"Database connection error"** - Check PostgreSQL is running
   ```bash
   # Verify PostgreSQL is running
   # Connection string in .env must be correct
   ```

3. **"Invalid credentials" still showing** - Restart backend after fixes
   ```bash
   # Ctrl+C to stop
   # npm run dev to restart with new code
   ```

---

## ✨ Summary

All critical authentication bugs have been fixed:
- ✅ Duplicate prevention (phone, email, username)
- ✅ Input validation (email format, phone digits)
- ✅ Error handling (database constraints)
- ✅ Better error messages (helps users understand issues)

The app should now handle registration and login properly with clear feedback to users about any issues!

---

**Status**: Ready for testing  
**Component**: Backend Authentication  
**Affected Endpoints**: `/auth/register-password`, `/auth/login-password`  
**No migrations needed**: Database schema already correct
