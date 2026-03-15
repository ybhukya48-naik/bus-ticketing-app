const express = require('express');
const { operatorLogin, buses, routes, schedules, bookings, createBus, createRoute, createSchedule } = require('../controllers/operatorController');

const router = express.Router();

router.post('/login', operatorLogin);
router.get('/buses', buses);
router.get('/routes', routes);
router.get('/schedules', schedules);
router.get('/bookings', bookings);
router.post('/buses', createBus);
router.post('/routes', createRoute);
router.post('/schedules', createSchedule);

module.exports = router;
