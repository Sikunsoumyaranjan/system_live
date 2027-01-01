const express = require('express');
const router = express.Router();

const profileController = require('../controllers/profile_controller');
const authMiddleware = require('../middleware/auth_middleware');
const uploadProfilePhoto = require('../middleware/upload_middleware');

router.use(authMiddleware);

router.get(
  '/me',
  profileController.getMyProfile
);

router.put(
  '/me',
  profileController.updateMyProfile
);

router.post(
  '/photo',
  uploadProfilePhoto,
  profileController.uploadProfilePhoto
);

module.exports = router;