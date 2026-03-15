const seatService = require('../services/seatService');

async function lockSeats(req, res, next) {
  try {
    const result = await seatService.lockSeats({
      scheduleId: req.body.scheduleId,
      seats: req.body.seats || [],
      userId: req.user.id,
      lockMinutes: req.body.lockMinutes || 5,
    });
    res.json(result);
  } catch (error) {
    next(error);
  }
}

async function releaseSeats(req, res, next) {
  try {
    const result = await seatService.releaseSeats({
      scheduleId: req.body.scheduleId,
      seats: req.body.seats || [],
      userId: req.user.id,
    });
    res.json(result);
  } catch (error) {
    next(error);
  }
}

module.exports = { lockSeats, releaseSeats };
