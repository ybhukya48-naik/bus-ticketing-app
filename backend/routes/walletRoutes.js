const express = require('express');
const {
	getWalletBalance,
	getWalletHistory,
	transferWalletCredits,
	addWalletMoney,
} = require('../controllers/walletController');
const { authMiddleware } = require('../middlewares/authMiddleware');

const router = express.Router();

router.get('/balance', authMiddleware, getWalletBalance);
router.get('/history', authMiddleware, getWalletHistory);
router.get('/transactions', authMiddleware, getWalletHistory);
router.post('/transfer', authMiddleware, transferWalletCredits);
router.post('/add-money', authMiddleware, addWalletMoney);

module.exports = router;
