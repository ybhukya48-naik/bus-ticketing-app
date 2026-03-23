const waitlistService = require('../services/waitlistService');

async function joinWaitlist(req, res, next) {
  try {
    const result = await waitlistService.joinWaitlist({
      scheduleId: req.body.scheduleId,
      userId: req.user.id,
      requestedSeatCount: req.body.requestedSeatCount || 1,
      distanceKm: req.body.distanceKm || 0,
      isFreeTravel: Boolean(req.body.isFreeTravel),
    });

    res.status(201).json(result);
  } catch (error) {
    next(error);
  }
}

async function listWaitlist(req, res, next) {
  try {
    const entries = await waitlistService.listWaitlist({
      scheduleId: req.params.scheduleId,
    });

    res.json({ entries });
  } catch (error) {
    next(error);
  }
}

async function processWaitlist(req, res, next) {
  try {
    const result = await waitlistService.processWaitlistForSchedule(req.params.scheduleId);
    res.json(result);
  } catch (error) {
    next(error);
  }
}

module.exports = { joinWaitlist, listWaitlist, processWaitlist };
