const journeyIntelligenceService = require('../services/journeyIntelligenceService');

async function getJourneyIntelligence(req, res, next) {
  try {
    const intelligence = await journeyIntelligenceService.getJourneyIntelligence({
      scheduleId: req.params.scheduleId,
      seatCount: req.query.seatCount,
      distanceKm: req.query.distanceKm,
      isFreeTravel: String(req.query.isFreeTravel || '').toLowerCase() === 'true',
    });

    res.json(intelligence);
  } catch (error) {
    next(error);
  }
}

module.exports = { getJourneyIntelligence };
