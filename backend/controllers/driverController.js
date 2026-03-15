const trackingService = require('../services/trackingService');

async function updateDriverLocation(req, res, next) {
  try {
    const payload = {
      busId: req.body.bus_id || req.body.busId,
      latitude: req.body.lat || req.body.latitude,
      longitude: req.body.lng || req.body.longitude,
      speed: req.body.speed || null,
      heading: req.body.heading || null,
      eta: req.body.eta || null,
      dataSource: 'driver_app',
      busNumber: req.body.bus_number || null,
    };

    const update = await trackingService.updateTracking(payload);
    res.status(201).json(update);
  } catch (error) {
    next(error);
  }
}

module.exports = { updateDriverLocation };
