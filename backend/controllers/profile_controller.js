const pool = require('../db');

// GET /api/profile/me
const getMyProfile = async (req, res) => {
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
       WHERE id = $1
       LIMIT 1`,
      [userId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'User not found',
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

// PUT /api/profile/me
const updateMyProfile = async (req, res) => {
  try {
    const userId = req.user.userId;

    let {
      full_name,
      username,
      date_of_birth,
      gender,
      bio,
    } = req.body;

    full_name = typeof full_name === 'string'
      ? full_name.trim()
      : '';

    username = typeof username === 'string'
      ? username.trim().toLowerCase()
      : '';

    bio = typeof bio === 'string' ? bio.trim() : '';

    gender = typeof gender === 'string' ? gender.trim() : '';

    if (full_name.length < 2 || full_name.length > 80) {
      return res.status(400).json({
        success: false,
        message: 'Full name must contain 2 to 80 characters',
      });
    }

    if (!/^[a-z0-9_]{3,30}$/.test(username)) {
      return res.status(400).json({
        success: false,
        message:
          'Username must be 3-30 characters and contain only letters, numbers or underscores',
      });
    }

    if (bio.length > 150) {
      return res.status(400).json({
        success: false,
        message: 'Bio cannot exceed 150 characters',
      });
    }

    const allowedGenders = [
      'Male',
      'Female',
      'Other',
      'Prefer not to say',
    ];

    if (!allowedGenders.includes(gender)) {
      return res.status(400).json({
        success: false,
        message: 'Please select a valid gender',
      });
    }

    if (
      typeof date_of_birth !== 'string' ||
      !/^\d{4}-\d{2}-\d{2}$/.test(date_of_birth)
    ) {
      return res.status(400).json({
        success: false,
        message: 'Date of birth must be in YYYY-MM-DD format',
      });
    }

    const dob = new Date(`${date_of_birth}T00:00:00.000Z`);

    if (
      Number.isNaN(dob.getTime()) ||
      dob.toISOString().slice(0, 10) !== date_of_birth
    ) {
      return res.status(400).json({
        success: false,
        message: 'Please enter a valid date of birth',
      });
    }

    const today = new Date();
    const todayUTC = new Date(
      Date.UTC(
        today.getUTCFullYear(),
        today.getUTCMonth(),
        today.getUTCDate()
      )
    );

    if (dob > todayUTC) {
      return res.status(400).json({
        success: false,
        message: 'Date of birth cannot be in the future',
      });
    }

    // Check whether username is already used by another account.
    const usernameCheck = await pool.query(
      `SELECT id
       FROM users
       WHERE LOWER(username) = LOWER($1)
         AND id <> $2
       LIMIT 1`,
      [username, userId]
    );

    if (usernameCheck.rows.length > 0) {
      return res.status(409).json({
        success: false,
        message: 'This username is already taken',
      });
    }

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
        full_name,
        username,
        date_of_birth,
        gender,
        bio || null,
        userId,
      ]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'User not found',
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Profile created successfully',
      data: result.rows[0],
    });
  } catch (error) {
    console.error('Update profile error:', error);

    // Handles a concurrent username collision.
    if (error.code === '23505') {
      return res.status(409).json({
        success: false,
        message: 'This username is already taken',
      });
    }

    return res.status(500).json({
      success: false,
      message: 'Unable to save profile',
    });
  }
};

module.exports = {
  getMyProfile,
  updateMyProfile,
};