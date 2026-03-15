const express = require('express');
const { getWalletBalance, getWalletHistory, transferWalletCredits } = require('../controllers/walletController');
const { authMiddleware } = require('../middlewares/authMiddleware');

const router = express.Router();

router.get('/balance', authMiddleware, getWalletBalance);
router.get('/history', authMiddleware, getWalletHistory);
router.post('/transfer', authMiddleware, transferWalletCredits);

module.exports = router;
