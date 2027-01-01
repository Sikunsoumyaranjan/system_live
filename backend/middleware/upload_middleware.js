const multer = require('multer');
const fs = require('fs');
const path = require('path');

const uploadDirectory = path.join(
  __dirname,
  '..',
  'uploads',
  'temp'
);

if (!fs.existsSync(uploadDirectory)) {
  fs.mkdirSync(uploadDirectory, { recursive: true });
}

const allowedMimeTypes = [
  'image/jpeg',
  'image/jpg',
  'image/png',
  'image/webp',
  'image/heic',
  'image/heif',
];

const allowedExtensions = [
  '.jpg',
  '.jpeg',
  '.png',
  '.webp',
  '.heic',
  '.heif',
];

const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, uploadDirectory);
  },

  filename: (req, file, cb) => {
    const extension = path.extname(file.originalname).toLowerCase();
    const safeExtension = allowedExtensions.includes(extension)
        ? extension
        : '.jpg';

    cb(
      null,
      `profile_${req.user.userId}_${Date.now()}${safeExtension}`
    );
  },
});

const fileFilter = (req, file, cb) => {
  const mime = (file.mimetype || '').toLowerCase();
  const extension = path.extname(file.originalname || '').toLowerCase();

  const validMime = allowedMimeTypes.includes(mime);
  const validExtension = allowedExtensions.includes(extension);

  console.log('Profile upload received:', {
    originalname: file.originalname,
    mimetype: file.mimetype,
  });

  if (validMime || validExtension) {
    return cb(null, true);
  }

  return cb(
    new Error('Unsupported image format. Please select JPG, PNG or WEBP.')
  );
};

const upload = multer({
  storage,
  fileFilter,
  limits: {
    fileSize: 5 * 1024 * 1024,
    files: 1,
  },
});

const uploadProfilePhoto = (req, res, next) => {
  upload.single('profile_image')(req, res, (error) => {
    if (error) {
      return res.status(400).json({
        success: false,
        message: error.message,
      });
    }

    if (!req.file) {
      return res.status(400).json({
        success: false,
        message: 'Please select a profile photo.',
      });
    }

    next();
  });
};

module.exports = uploadProfilePhoto;