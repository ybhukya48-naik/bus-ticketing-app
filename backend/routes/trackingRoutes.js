const express = require('express');
const { getTrackingByBusId, updateTracking, getLiveBuses, getBusStops, getBusRoute } = require('../controllers/trackingController');

const router = express.Router();

router.get('/live', getLiveBuses);
router.get('/bus/:busId', getTrackingByBusId);
router.get('/bus/:busId/route', getBusRoute);
router.get('/:busId/stops', getBusStops);
router.get('/:busId', getTrackingByBusId);
router.post('/update', updateTracking);

module.exports = router;
