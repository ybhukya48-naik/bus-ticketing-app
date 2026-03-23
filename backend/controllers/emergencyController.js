const emergencyService = require('../services/emergencyService');

async function triggerSos(req, res, next) {
  try {
    const result = await emergencyService.triggerSosAlert({
      userId: req.user.id,
      scheduleId: req.body.scheduleId,
      busId: req.body.busId,
      latitude: req.body.latitude,
      longitude: req.body.longitude,
      message: req.body.message,
      severity: req.body.severity || 'high',
    });

    res.status(201).json(result);
  } catch (error) {
    next(error);
  }
}

module.exports = { triggerSos };
