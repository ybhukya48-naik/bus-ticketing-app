const trackingService = require('../services/trackingService');

async function getTrackingByBusId(req, res, next) {
  try {
    const tracking = await trackingService.getTracking(req.params.busId);
    res.json(tracking || {});
  } catch (error) {
    next(error);
  }
}

async function updateTracking(req, res, next) {
  try {
    const update = await trackingService.updateTracking(req.body);
    res.status(201).json(update);
  } catch (error) {
    next(error);
  }
}

async function getLiveBuses(req, res, next) {
  try {
    const city = req.query.city || 'Hyderabad';
    const live = await trackingService.getLiveBusesByCity(city);
    res.json({ city, live });
  } catch (error) {
    next(error);
  }
}

async function getBusStops(req, res, next) {
  try {
    const stops = await trackingService.getStopsByBus(req.params.busId);
    res.json({ busId: req.params.busId, stops });
  } catch (error) {
    next(error);
  }
}

async function getBusRoute(req, res, next) {
  try {
    const route = await trackingService.getRouteByBus(req.params.busId);
    res.json(route || {});
  } catch (error) {
    next(error);
  }
}

module.exports = { getTrackingByBusId, updateTracking, getLiveBuses, getBusStops, getBusRoute };
