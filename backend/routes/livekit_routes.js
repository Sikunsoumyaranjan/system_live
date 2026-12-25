const express = require('express');
const router = express.Router();

const {
  createRoomToken,
} = require('../controllers/livekit_controller');

router.post('/token', createRoomToken);

module.exports = router;