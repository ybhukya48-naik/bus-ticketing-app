const express = require('express');
const { initiatePayment, verifyPayment, razorpayWebhook } = require('../controllers/paymentController');
const { authMiddleware } = require('../middlewares/authMiddleware');

const router = express.Router();

router.post('/webhook', razorpayWebhook);
router.post('/initiate', authMiddleware, initiatePayment);
router.post('/verify', authMiddleware, verifyPayment);

module.exports = router;
