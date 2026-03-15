const express = require('express');
const { lockSeats, releaseSeats } = require('../controllers/seatController');
const { authMiddleware } = require('../middlewares/authMiddleware');

const router = express.Router();

router.post('/lock', authMiddleware, lockSeats);
router.post('/release', authMiddleware, releaseSeats);

module.exports = router;
