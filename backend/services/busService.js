const busModel = require('../models/busModel');

async function search(payload) {
  if (!payload.source || !payload.destination || !payload.journeyDate) {
    const error = new Error('source, destination, and journeyDate are required');
    error.statusCode = 400;
    throw error;
  }

  return busModel.searchBuses(payload);
}

async function getSearchableStops() {
  return busModel.getSearchableStops();
}

async function getDetails(scheduleId) {
  const bus = await busModel.getBusByScheduleId(scheduleId);
  if (!bus) {
    const error = new Error('Bus schedule not found');
    error.statusCode = 404;
    throw error;
  }

  return bus;
}

async function getSeats(scheduleId) {
  return busModel.getSeatsByScheduleId(scheduleId);
}

async function getBoardingPoints(scheduleId) {
  const list = await busModel.getBoardingByScheduleId(scheduleId);
  return {
    boarding: list.filter((item) => item.point_type === 'boarding'),
    dropping: list.filter((item) => item.point_type === 'dropping')
  };
}

module.exports = { search, getSearchableStops, getDetails, getSeats, getBoardingPoints };
