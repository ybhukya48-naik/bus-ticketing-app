const express = require('express');
const { getJourneyIntelligence } = require('../controllers/journeyIntelligenceController');

const router = express.Router();

router.get('/:scheduleId', getJourneyIntelligence);

module.exports = router;
