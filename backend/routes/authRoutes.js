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
