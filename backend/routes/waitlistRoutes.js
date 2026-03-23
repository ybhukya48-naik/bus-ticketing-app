const express = require('express');
const { authMiddleware } = require('../middlewares/authMiddleware');
const { joinWaitlist, listWaitlist, processWaitlist } = require('../controllers/waitlistController');

const router = express.Router();

router.post('/join', authMiddleware, joinWaitlist);
router.get('/:scheduleId', authMiddleware, listWaitlist);
router.post('/:scheduleId/process', authMiddleware, processWaitlist);

module.exports = router;
