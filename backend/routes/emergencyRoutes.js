const express = require('express');
const { authMiddleware } = require('../middlewares/authMiddleware');
const { triggerSos } = require('../controllers/emergencyController');

const router = express.Router();

router.post('/sos', authMiddleware, triggerSos);

module.exports = router;
