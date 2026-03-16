const parcelService = require('../services/parcelService');

async function estimateParcelPricing(req, res, next) {
  try {
    const result = await parcelService.estimateParcelPricing(req.body);
    res.json(result);
  } catch (error) {
    next(error);
  }
}

async function createParcelBooking(req, res, next) {
  try {
    const result = await parcelService.createParcelBooking({
      ...req.body,
      userId: req.user?.id ?? null,
    });
    res.status(201).json(result);
  } catch (error) {
    next(error);
  }
}

async function trackParcel(req, res, next) {
  try {
    const parcelId = req.params.parcelId || req.query.parcelId;
    const result = await parcelService.trackParcel(parcelId);
    res.json(result);
  } catch (error) {
    next(error);
  }
}

async function listUserParcels(req, res, next) {
  try {
    const parcels = await parcelService.listUserParcels(req.user.id);
    res.json({ parcels });
  } catch (error) {
    next(error);
  }
}

async function updateParcelStatus(req, res, next) {
  try {
    const result = await parcelService.updateParcelStatus({
      parcelId: req.params.parcelId,
      status: req.body.status,
      note: req.body.note,
    });
    res.json(result);
  } catch (error) {
    next(error);
  }
}

module.exports = {
  estimateParcelPricing,
  createParcelBooking,
  trackParcel,
  listUserParcels,
  updateParcelStatus,
};
