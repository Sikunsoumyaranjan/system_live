const express = require('express');
const authMiddleware = require('../middleware/auth_middleware');
const {
  hostToken,
  viewerToken,
  listLiveRooms,
  roomCover,
} = require('../controllers/livekit_controller');

const router = express.Router();

router.post('/token', (req, res, next) => {
  if (req.body?.role === 'viewer') return viewerToken(req, res);
  if (req.body?.role !== 'host') {
    return res.status(400).json({ success: false, message: 'A live role is required' });
  }

  // The local development app can start at Home while sign-in is being tested.
  if (process.env.NODE_ENV === 'production') {
    return authMiddleware(req, res, () => hostToken(req, res).catch(next));
  }
  return hostToken(req, res);
});
router.get('/rooms', listLiveRooms);
router.get('/rooms/:roomName/cover', roomCover);

module.exports = router;
