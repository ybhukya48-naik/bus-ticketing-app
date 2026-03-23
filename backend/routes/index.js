const express = require('express');
const authRoutes = require('./authRoutes');
const busRoutes = require('./busRoutes');
const bookingRoutes = require('./bookingRoutes');
const paymentRoutes = require('./paymentRoutes');
const walletRoutes = require('./walletRoutes');
const trackingRoutes = require('./trackingRoutes');
const adminRoutes = require('./adminRoutes');
const operatorRoutes = require('./operatorRoutes');
const driverRoutes = require('./driverRoutes');
const transportRoutes = require('./transportRoutes');
const seatRoutes = require('./seatRoutes');
const parcelRoutes = require('./parcelRoutes');
const mobilityHubRoutes = require('./mobilityHubRoutes');
const journeyIntelligenceRoutes = require('./journeyIntelligenceRoutes');
const waitlistRoutes = require('./waitlistRoutes');
const emergencyRoutes = require('./emergencyRoutes');
const { searchBuses } = require('../controllers/busController');
const { trackParcel } = require('../controllers/parcelController');
const {
	getPromotions,
	getHotels,
} = require('../controllers/mobilityHubController');

const router = express.Router();

router.use('/auth', authRoutes);
router.use('/buses', busRoutes);
router.use('/bookings', bookingRoutes);
router.use('/payments', paymentRoutes);
router.use('/wallet', walletRoutes);
router.use('/tracking', trackingRoutes);
router.use('/admin', adminRoutes);
router.use('/operator', operatorRoutes);
router.use('/driver', driverRoutes);
router.use('/transport', transportRoutes);
router.use('/seats', seatRoutes);
router.use('/parcel', parcelRoutes);
router.use('/parcels', parcelRoutes);
router.use('/hub', mobilityHubRoutes);
router.use('/journey-intelligence', journeyIntelligenceRoutes);
router.use('/waitlist', waitlistRoutes);
router.use('/emergency', emergencyRoutes);

router.get('/search-buses', searchBuses);
router.get('/buses', searchBuses);
router.get('/parcel/:id', (req, res, next) => {
	req.params.parcelId = req.params.id;
	trackParcel(req, res, next);
});
router.get('/promotions', getPromotions);
router.get('/hotels', getHotels);

module.exports = router;
