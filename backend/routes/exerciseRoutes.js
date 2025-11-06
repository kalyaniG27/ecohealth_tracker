const express = require('express');
const { logExercise, getUserExerciseLogs, getEnvironmentalImpact } = require('../controllers/exerciseController');

const router = express.Router();

router.post('/log', logExercise);
router.get('/user/:user_id', getUserExerciseLogs);
router.get('/environment/:user_id', getEnvironmentalImpact);

module.exports = router;