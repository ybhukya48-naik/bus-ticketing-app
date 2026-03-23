const seatService = require('../services/seatService');
const waitlistService = require('../services/waitlistService');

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

    try {
      await waitlistService.processWaitlistForSchedule(req.body.scheduleId);
    } catch (_) {
      // Release flow remains successful even if waitlist processing fails.
    }

    res.json(result);
  } catch (error) {
    next(error);
  }
}

async function suggestSeats(req, res, next) {
  try {
    const result = await seatService.suggestSeats({
      scheduleId: req.body.scheduleId,
      seatCount: req.body.seatCount || 1,
      distanceKm: req.body.distanceKm || 0,
      isFreeTravel: Boolean(req.body.isFreeTravel),
    });
    res.json(result);
  } catch (error) {
    next(error);
  }
}

async function releaseExpiredLocks(req, res, next) {
  try {
    const result = await seatService.releaseExpiredLocks(req.params.scheduleId);

    if ((result.releasedSeats || 0) > 0) {
      try {
        await waitlistService.processWaitlistForSchedule(req.params.scheduleId);
      } catch (_) {
        // Lock release remains successful even if waitlist processing fails.
      }
    }

    res.json(result);
  } catch (error) {
    next(error);
  }
}

module.exports = { lockSeats, releaseSeats, suggestSeats, releaseExpiredLocks };
