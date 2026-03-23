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

async function sendUserOtp(phoneNumber) {
  if (!phoneNumber) {
    const error = new Error('Phone number is required');
    error.statusCode = 400;
    throw error;
  }

  const otp = generateOtp();
  const expiresAt = new Date(Date.now() + 2 * 60 * 1000);
  await storeOtp({ phoneNumber, otpCode: otp, expiresAt });
  await sendOtpSms(phoneNumber, otp);

  return {
    message: 'OTP sent successfully',
    expirySeconds: 120,
  };
}

async function verifyUserOtp(phoneNumber, otp) {
  if (!phoneNumber || !otp) {
    const error = new Error('Phone number and OTP are required');
    error.statusCode = 400;
    throw error;
  }

  const record = await fetchLatestActiveOtp(phoneNumber);
  const expired = !record || new Date(record.expires_at).getTime() < Date.now();
  const invalid = !record || record.is_used || record.otp_code !== otp;
  if (expired || invalid) {
    const error = new Error('Invalid or expired OTP');
    error.statusCode = 400;
    throw error;
  }

  await markOtpUsed(record.id);

  let user = await findUserByPhone(phoneNumber);
  if (!user) {
    user = await createUser({ phone: phoneNumber, name: 'Phone User' });
  }

  await updateLastLogin(user.id);
  const token = signToken(user);
  return { user: toPublicUser(user), token };
}

async function registerWithPassword(payload) {
  const username = payload.username?.trim();
  const password = payload.password;
  const email = payload.email?.trim().toLowerCase();
  const phone = (payload.phoneNumber || payload.phone || '').trim();

  // Validate inputs
  if (!username || !password || password.length < 6 || !phone) {
    const error = new Error('Username, mobile number and password (min 6 chars) are required');
    error.statusCode = 400;
    throw error;
  }

  // Validate email if provided
  if (email && !email.match(/^[^\s@]+@[^\s@]+\.[^\s@]+$/)) {
    const error = new Error('Please provide a valid email address');
    error.statusCode = 400;
    throw error;
  }

  // Validate phone format (basic: at least 10 digits)
  const phoneDigitsOnly = phone.replace(/\D/g, '');
  if (phoneDigitsOnly.length < 10) {
    const error = new Error('Phone number must have at least 10 digits');
    error.statusCode = 400;
    throw error;
  }

  // Check for duplicate username
  const existingUsername = await findUserByIdentifier(username);
  if (existingUsername) {
    const error = new Error('Username already exists');
    error.statusCode = 409;
    throw error;
  }

  // Check for duplicate phone
  const existingPhone = await findUserByIdentifier(phone);
  if (existingPhone) {
    const error = new Error('Phone number already registered');
    error.statusCode = 409;
    throw error;
  }

  // Check for duplicate email if provided
  if (email) {
    const existingEmail = await findUserByIdentifier(email);
    if (existingEmail) {
      const error = new Error('Email already registered');
      error.statusCode = 409;
      throw error;
    }
  }

  const passwordHash = await bcrypt.hash(password, 10);
  const user = await createPasswordUser({
    username,
    passwordHash,
    phone,
    email: email || null,
    name: payload.name?.trim() || null,
  });
  await updateLastLogin(user.id);
  const token = signToken(user);
  return { user: toPublicUser(user), token };
}

async function loginWithPassword(payload) {
  const identifier = payload.identifier?.trim();
  const password = payload.password;
  if (!identifier || !password) {
    const error = new Error('Email/username and password are required');
    error.statusCode = 400;
    throw error;
  }

  const user = await findUserByIdentifier(identifier);
  if (!user) {
    const error = new Error('User not found. Please register first.');
    error.statusCode = 401;
    throw error;
  }

  if (!user.password_hash) {
    const error = new Error('This account does not have a password set. Use OTP or Google login instead.');
    error.statusCode = 401;
    throw error;
  }

  let passwordMatches = false;
  try {
    passwordMatches = await bcrypt.compare(password, user.password_hash);
  } catch (err) {
    const error = new Error('Password verification failed');
    error.statusCode = 500;
    throw error;
  }

  if (!passwordMatches) {
    const error = new Error('Invalid credentials. Please check your password.');
    error.statusCode = 401;
    throw error;
  }

  await updateLastLogin(user.id);
  const token = signToken(user);
  return { user: toPublicUser(user), token };
}

async function loginWithGoogle(payload) {
  const idToken = payload.idToken;
  if (!idToken) {
    const error = new Error('Google ID token is required');
    error.statusCode = 400;
    throw error;
  }

  let ticket;
  try {
    const verifyOptions = { idToken };
    if (process.env.GOOGLE_CLIENT_ID) {
      verifyOptions.audience = process.env.GOOGLE_CLIENT_ID;
    }
    ticket = await googleClient.verifyIdToken(verifyOptions);
  } catch {
    const error = new Error('Invalid Google token');
    error.statusCode = 401;
    throw error;
  }

  const claims = ticket.getPayload() || {};
  if (!claims.sub) {
    const error = new Error('Invalid Google token payload');
    error.statusCode = 401;
    throw error;
  }

  const user = await upsertGoogleUser({
    googleSub: claims.sub,
    email: claims.email,
    name: claims.name,
  });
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

  return {
    user: {
      id: user.id,
      name: user.name || user.full_name || null,
      email: user.email || null,
      phoneNumber: user.phone_number || null,
      username: user.username || null,
      authProvider: user.auth_provider || null,
      city: user.city || null,
      savedPassengers: user.saved_passengers || [],
      walletBalance: Number(user.wallet_balance || 0),
      lastLogin: user.last_login,
    },
  };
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
