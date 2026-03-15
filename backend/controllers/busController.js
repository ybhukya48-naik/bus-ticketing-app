const busService = require('../services/busService');

async function searchBuses(req, res, next) {
  try {
    const buses = await busService.search(req.query);
    res.json({ buses });
  } catch (error) {
    next(error);
  }
}

async function getSearchableStops(req, res, next) {
  try {
    const stops = await busService.getSearchableStops();
    res.json({ stops });
  } catch (error) {
    next(error);
  }
}

async function getBusDetails(req, res, next) {
  try {
    const bus = await busService.getDetails(req.params.id);
    res.json(bus);
  } catch (error) {
    next(error);
  }
}

async function getBusSeats(req, res, next) {
  try {
    const seats = await busService.getSeats(req.params.id);
    res.json(seats);
  } catch (error) {
    next(error);
  }
}

async function getBoardingPoints(req, res, next) {
  try {
    const points = await busService.getBoardingPoints(req.params.id);
    res.json(points);
  } catch (error) {
    next(error);
  }
}

module.exports = { searchBuses, getSearchableStops, getBusDetails, getBusSeats, getBoardingPoints };
