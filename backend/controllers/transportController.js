const { syncTgsrtcRoutes, fetchTgsrtcTrackingFeed } = require('../services/transportIntegrationService');

async function syncRoutes(_req, res, next) {
  try {
    const result = await syncTgsrtcRoutes();
    res.json(result);
  } catch (error) {
    next(error);
  }
}

async function getTgsrtcTracking(_req, res, next) {
  try {
    const data = await fetchTgsrtcTrackingFeed();
    res.json({ data });
  } catch (error) {
    next(error);
  }
}

module.exports = { syncRoutes, getTgsrtcTracking };
