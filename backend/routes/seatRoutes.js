const express = require('express');
const { lockSeats, releaseSeats, suggestSeats, releaseExpiredLocks } = require('../controllers/seatController');
const { authMiddleware } = require('../middlewares/authMiddleware');

const router = express.Router();

router.post('/lock', authMiddleware, lockSeats);
router.post('/release', authMiddleware, releaseSeats);
router.post('/suggest', authMiddleware, suggestSeats);
router.post('/release-expired/:scheduleId', authMiddleware, releaseExpiredLocks);

module.exports = router;
