const express = require('express');
const { getMyProfile, updateMyProfile } = require('../controllers/profile_controller');
const authMiddleware = require('../middleware/auth_middleware');

const router = express.Router();

router.use(authMiddleware);
router.get('/me', getMyProfile);
router.put('/me', updateMyProfile);

module.exports = router;
