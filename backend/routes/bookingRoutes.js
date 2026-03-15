const express = require('express');
const { createBooking, getUserBookings, cancelBooking, getTicket, scanTicket } = require('../controllers/bookingController');
const { authMiddleware } = require('../middlewares/authMiddleware');

const router = express.Router();

router.post('/create', authMiddleware, createBooking);
router.get('/user', authMiddleware, getUserBookings);
router.get('/:bookingId/ticket', authMiddleware, getTicket);
router.get('/scan/:bookingId', scanTicket);
router.post('/cancel', authMiddleware, cancelBooking);

module.exports = router;
