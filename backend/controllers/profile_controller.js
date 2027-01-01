const pool = require('../db');
const cloudinary = require('../config/cloudinary');
const fs = require('fs/promises');

// ==========================================
// GET MY PROFILE
// ==========================================

exports.getMyProfile = async (req, res) => {
  try {
    const userId = req.user.userId;

    const result = await pool.query(
      `SELECT
        id,
        phone_number,
        full_name,
        username,
        date_of_birth,
        gender,
        bio,
        profile_image,
        profile_completed,
        is_verified,
        role
       FROM users
       WHERE id = $1`,
      [userId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'User profile not found',
      });
    }

    return res.status(200).json({
      success: true,
      data: result.rows[0],
    });
  } catch (error) {
    console.error('Get profile error:', error);

    return res.status(500).json({
      success: false,
      message: 'Unable to load profile',
    });
  }
};

// ==========================================
// UPDATE PROFILE DETAILS
// ==========================================

exports.updateMyProfile = async (req, res) => {
  try {
    const userId = req.user.userId;

    const {
      full_name,
      username,
      date_of_birth,
      gender,
      bio,
    } = req.body;

    const cleanName = String(full_name || '').trim();

    const cleanUsername = String(username || '')
      .trim()
      .toLowerCase();

    const cleanBio = String(bio || '').trim();

    // Validate full name
    if (cleanName.length < 2 || cleanName.length > 80) {
      return res.status(400).json({
        success: false,
        message: 'Name must contain 2 to 80 characters',
      });
    }

    // Validate username
    if (!/^[a-z0-9_]{3,30}$/.test(cleanUsername)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid username',
      });
    }

    // Validate bio
    if (cleanBio.length > 150) {
      return res.status(400).json({
        success: false,
        message: 'Bio cannot exceed 150 characters',
      });
    }

    // Validate gender
    const allowedGenders = [
      'Male',
      'Female',
      'Other',
      'Prefer not to say',
    ];

    if (!allowedGenders.includes(gender)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid gender',
      });
    }

    // Validate date of birth
    const dob = String(date_of_birth || '');

    const dobMatch = /^(\d{4})-(\d{2})-(\d{2})$/.exec(dob);

    if (!dobMatch) {
      return res.status(400).json({
        success: false,
        message: 'Invalid date of birth',
      });
    }

    const year = Number(dobMatch[1]);
    const month = Number(dobMatch[2]);
    const day = Number(dobMatch[3]);

    const parsedDate = new Date(Date.UTC(year, month - 1, day));

    const validDate =
      parsedDate.getUTCFullYear() === year &&
      parsedDate.getUTCMonth() === month - 1 &&
      parsedDate.getUTCDate() === day;

    const today = new Date();
    today.setUTCHours(0, 0, 0, 0);

    if (!validDate || parsedDate > today) {
      return res.status(400).json({
        success: false,
        message: 'Invalid date of birth',
      });
    }

    // Check duplicate username
    const duplicate = await pool.query(
      `SELECT id
       FROM users
       WHERE LOWER(username) = LOWER($1)
       AND id != $2`,
      [cleanUsername, userId]
    );

    if (duplicate.rows.length > 0) {
      return res.status(409).json({
        success: false,
        message: 'Username is already taken',
      });
    }

    // Update profile
    const result = await pool.query(
      `UPDATE users
       SET
         full_name = $1,
         username = $2,
         date_of_birth = $3,
         gender = $4,
         bio = $5,
         profile_completed = TRUE,
         updated_at = NOW()
       WHERE id = $6
       RETURNING
         id,
         phone_number,
         full_name,
         username,
         date_of_birth,
         gender,
         bio,
         profile_image,
         profile_completed,
         is_verified,
         role`,
      [
        cleanName,
        cleanUsername,
        dob,
        gender,
        cleanBio,
        userId,
      ]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'User profile not found',
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Profile updated successfully',
      data: result.rows[0],
    });

  } catch (error) {
    console.error('Update profile error:', error);

    if (error.code === '23505') {
      return res.status(409).json({
        success: false,
        message: 'Username is already taken',
      });
    }

    return res.status(500).json({
      success: false,
      message: 'Unable to update profile',
    });
  }
};

// ==========================================
// UPLOAD PROFILE PHOTO TO CLOUDINARY
// ==========================================

exports.uploadProfilePhoto = async (req, res) => {
  let uploadedFilePath = null;
  let uploadResult = null;

  let stage = 'initialization';

  try {
    const userId = req.user.userId;

    // Check uploaded file
    stage = 'file validation';

    if (!req.file) {
      return res.status(400).json({
        success: false,
        message: 'Please select a profile photo',
      });
    }

    uploadedFilePath = req.file.path;

    console.log('Profile photo upload started:', {
      userId,
      fileName: req.file.originalname,
      mimeType: req.file.mimetype,
      fileSize: req.file.size,
      filePath: uploadedFilePath,
    });

    // Check Cloudinary configuration
    stage = 'Cloudinary configuration';

    const cloudConfig = cloudinary.config();

    if (
      !cloudConfig.cloud_name ||
      !cloudConfig.api_key ||
      !cloudConfig.api_secret
    ) {
      throw new Error(
        'Cloudinary configuration is incomplete. Check backend environment variables.'
      );
    }

    // Upload image to Cloudinary
    stage = 'Cloudinary upload';

    uploadResult = await cloudinary.uploader.upload(
      uploadedFilePath,
      {
        folder: 'system_live/profile_photos',
        public_id: `user_${userId}`,
        overwrite: true,
        resource_type: 'image',
        transformation: [
          {
            width: 600,
            height: 600,
            crop: 'limit',
            quality: 'auto',
            fetch_format: 'auto',
          },
        ],
      }
    );

    if (!uploadResult.secure_url) {
      throw new Error(
        'Cloudinary did not return a secure image URL'
      );
    }

    console.log('Cloudinary upload successful:', {
      publicId: uploadResult.public_id,
      format: uploadResult.format,
    });

    // Save image URL in PostgreSQL
    stage = 'PostgreSQL profile update';

    const result = await pool.query(
      `UPDATE users
       SET
         profile_image = $1,
         updated_at = NOW()
       WHERE id = $2
       RETURNING id, profile_image`,
      [
        uploadResult.secure_url,
        userId,
      ]
    );

    if (result.rows.length === 0) {
      throw new Error(
        'User not found while saving profile photo'
      );
    }

    console.log(
      'Profile photo saved in database:',
      userId
    );

    return res.status(200).json({
      success: true,
      message: 'Profile photo uploaded successfully',
      data: result.rows[0],
    });

  } catch (error) {
    console.error('================================');
    console.error('PROFILE PHOTO UPLOAD FAILED');
    console.error('Failed stage:', stage);
    console.error('Error name:', error.name);
    console.error('Error message:', error.message);
    console.error(
      'Cloudinary HTTP code:',
      error.http_code || 'N/A'
    );
    console.error('================================');

    // Clean up newly uploaded Cloudinary asset
    // if PostgreSQL update failed.
    if (
      uploadResult?.public_id &&
      stage === 'PostgreSQL profile update'
    ) {
      try {
        await cloudinary.uploader.destroy(
          uploadResult.public_id,
          { resource_type: 'image' }
        );

        console.log(
          'Uncommitted Cloudinary image cleaned up.'
        );
      } catch (cleanupError) {
        console.error(
          'Cloudinary cleanup failed:',
          cleanupError.message
        );
      }
    }

    return res.status(500).json({
      success: false,
      message: `Profile photo upload failed at ${stage}: ${error.message}`,
    });

  } finally {
    // Always remove temporary local image.
    if (uploadedFilePath) {
      try {
        await fs.unlink(uploadedFilePath);
      } catch (cleanupError) {
        if (cleanupError.code !== 'ENOENT') {
          console.error(
            'Temporary image cleanup error:',
            cleanupError.message
          );
        }
      }
    }
  }
};