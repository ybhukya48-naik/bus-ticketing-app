const express = require('express');
const {
	dashboard,
	bookings,
	revenue,
	manageEntities,
	adminLogin,
	liveTracking,
	refundBooking,
	activeEmergencyAlerts,
	waitlistOverview,
	resolveEmergencyAlert,
	processWaitlist,
} = require('../controllers/adminController');
const { authMiddleware, requireRole } = require('../middlewares/authMiddleware');

const router = express.Router();

router.post('/login', adminLogin);
router.get('/dashboard', authMiddleware, requireRole('admin'), dashboard);
router.get('/bookings', authMiddleware, requireRole('admin'), bookings);
router.get('/revenue', authMiddleware, requireRole('admin'), revenue);
router.get('/tracking/live', authMiddleware, requireRole('admin'), liveTracking);
router.get('/emergency/active', authMiddleware, requireRole('admin'), activeEmergencyAlerts);
router.post('/emergency/:alertId/resolve', authMiddleware, requireRole('admin'), resolveEmergencyAlert);
router.get('/waitlist/overview', authMiddleware, requireRole('admin'), waitlistOverview);
router.post('/waitlist/:scheduleId/process', authMiddleware, requireRole('admin'), processWaitlist);
router.get('/manage/:entity', authMiddleware, requireRole('admin'), manageEntities);
router.post('/refunds', authMiddleware, requireRole('admin'), refundBooking);

module.exports = router;
