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
