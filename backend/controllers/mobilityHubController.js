const mobilityHubService = require('../services/mobilityHubService');

async function getOffers(_req, res, next) {
  try {
    const offers = await mobilityHubService.listOffers();
    res.json({ offers });
  } catch (error) {
    next(error);
  }
}

async function getPromotions(req, res, next) {
  return getOffers(req, res, next);
}

async function getAdvertisements(_req, res, next) {
  try {
    const ads = await mobilityHubService.listAdvertisements();
    res.json({ ads });
  } catch (error) {
    next(error);
  }
}

async function createAdvertisement(req, res, next) {
  try {
    const ad = await mobilityHubService.createAdvertisement(req.body);
    res.status(201).json(ad);
  } catch (error) {
    next(error);
  }
}

async function getPartners(_req, res, next) {
  try {
    const partners = await mobilityHubService.listPartners();
    res.json({ partners });
  } catch (error) {
    next(error);
  }
}

async function getHotels(_req, res, next) {
  try {
    const hotels = await mobilityHubService.listHotels();
    res.json({ hotels });
  } catch (error) {
    next(error);
  }
}

async function createPartner(req, res, next) {
  try {
    const partner = await mobilityHubService.createPartner(req.body);
    res.status(201).json(partner);
  } catch (error) {
    next(error);
  }
}

async function getProfileStats(req, res, next) {
  try {
    const stats = await mobilityHubService.profileStats(req.user.id);
    res.json(stats);
  } catch (error) {
    next(error);
  }
}

module.exports = {
  getOffers,
  getPromotions,
  getAdvertisements,
  createAdvertisement,
  getPartners,
  getHotels,
  createPartner,
  getProfileStats,
};
