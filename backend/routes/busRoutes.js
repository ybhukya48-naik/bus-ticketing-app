const express = require('express');
const { searchBuses, getSearchableStops, getBusDetails, getBusSeats, getBoardingPoints } = require('../controllers/busController');

const router = express.Router();

router.get('/', searchBuses);
router.get('/search', searchBuses);
router.get('/cities', getSearchableStops);
router.get('/:id', getBusDetails);
router.get('/:id/seats', getBusSeats);
router.get('/:id/boarding', getBoardingPoints);

module.exports = router;
