const express = require('express');

const {
  estimateParcelPricing,
  createParcelBooking,
  trackParcel,
  listUserParcels,
  updateParcelStatus,
} = require('../controllers/parcelController');
const { authMiddleware, requireRole } = require('../middlewares/authMiddleware');

const router = express.Router();

router.post('/pricing', estimateParcelPricing);
router.get('/track/:parcelId', trackParcel);
router.post('/book', authMiddleware, createParcelBooking);
router.get('/user', authMiddleware, listUserParcels);
router.patch('/:parcelId/status', authMiddleware, requireRole('admin'), updateParcelStatus);

module.exports = router;
