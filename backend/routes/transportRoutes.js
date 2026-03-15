const express = require('express');
const { syncRoutes, getTgsrtcTracking } = require('../controllers/transportController');

const router = express.Router();

router.post('/tgsrtc/sync-routes', syncRoutes);
router.get('/tgsrtc/tracking', getTgsrtcTracking);

module.exports = router;
