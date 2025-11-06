const express = require('express');
const { logFood, getUserFoodLogs, getTodaySummary } = require('../controllers/foodController');

const router = express.Router();

router.post('/log', logFood);
router.get('/user/:user_id', getUserFoodLogs);
router.get('/summary/:user_id/today', getTodaySummary);

module.exports = router;