const express = require('express');

const {
  getOffers,
  getPromotions,
  getAdvertisements,
  createAdvertisement,
  getPartners,
  getHotels,
  createPartner,
  getProfileStats,
} = require('../controllers/mobilityHubController');
const { authMiddleware } = require('../middlewares/authMiddleware');

const router = express.Router();

router.get('/offers', getOffers);
router.get('/promotions', getPromotions);
router.get('/ads', getAdvertisements);
router.post('/ads', createAdvertisement);
router.get('/partners', getPartners);
router.get('/hotels', getHotels);
router.post('/partners', createPartner);
router.get('/profile/stats', authMiddleware, getProfileStats);

module.exports = router;
