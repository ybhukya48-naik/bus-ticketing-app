const express = require('express');
const { updateDriverLocation } = require('../controllers/driverController');

const router = express.Router();

router.post('/location', updateDriverLocation);

module.exports = router;
