const pool = require('../db');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

const DEMO_MODE = process.env.OTP_DEMO_MODE === 'true';
const DEMO_OTP = '123456';
const OTP_EXPIRY_MINUTES = 5;

// SEND OTP
const sendOtp = async (req, res) => {
  try {
    const { phone } = req.body;

    if (!phone || !/^[6-9]\d{9}$/.test(phone)) {
      return res.status(400).json({
        success: false,
        message: 'Enter a valid 10-digit Indian mobile number'
      });
    }

    // Generate demo OTP or a random production OTP
    const otp = DEMO_MODE
      ? DEMO_OTP
      : String(Math.floor(100000 + Math.random() * 900000));

    const otpHash = await bcrypt.hash(otp, 10);

    await pool.query(
      `INSERT INTO otp_verifications
       (phone_number, otp_hash, expires_at)
       VALUES ($1, $2, NOW() + INTERVAL '5 minutes')`,
      [phone, otpHash]
    );

    // Production SMS provider will be integrated here.
    res.json({
      success: true,
      message: 'OTP request created',
      ...(DEMO_MODE ? { demoOtp: otp } : {})
    });

  } catch (error) {
    console.error('Send OTP error:', error.message);
    res.status(500).json({
      success: false,
      message: 'Unable to send OTP'
    });
  }
};

// VERIFY OTP
const verifyOtp = async (req, res) => {
  try {
    const { phone, otp } = req.body;

    if (!phone || !/^[6-9]\d{9}$/.test(phone) ||
        !otp || !/^\d{6}$/.test(otp)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid phone number or OTP'
      });
    }

    const result = await pool.query(
      `SELECT * FROM otp_verifications
       WHERE phone_number = $1
       AND verified = FALSE
       ORDER BY created_at DESC
       LIMIT 1`,
      [phone]
    );

    if (result.rows.length === 0) {
      return res.status(400).json({
        success: false,
        message: 'OTP not found. Request a new OTP.'
      });
    }

    const record = result.rows[0];

    if (new Date(record.expires_at) < new Date()) {
      return res.status(400).json({
        success: false,
        message: 'OTP expired. Request a new OTP.'
      });
    }

    if (record.attempts >= 5) {
      return res.status(429).json({
        success: false,
        message: 'Too many attempts. Request a new OTP.'
      });
    }

    const validOtp = await bcrypt.compare(otp, record.otp_hash);

    if (!validOtp) {
      await pool.query(
        `UPDATE otp_verifications
         SET attempts = attempts + 1
         WHERE id = $1`,
        [record.id]
      );

      return res.status(400).json({
        success: false,
        message: 'Incorrect OTP'
      });
    }

    await pool.query(
      `UPDATE otp_verifications
       SET verified = TRUE
       WHERE id = $1`,
      [record.id]
    );

    const userResult = await pool.query(
      `INSERT INTO users (phone_number, is_verified)
       VALUES ($1, TRUE)
       ON CONFLICT (phone_number)
       DO UPDATE SET is_verified = TRUE, updated_at = NOW()
       RETURNING id, phone_number, full_name, role`,
      [phone]
    );

    if (!process.env.JWT_SECRET) {
      throw new Error('JWT_SECRET is not configured');
    }

    const user = userResult.rows[0];

    const token = jwt.sign(
      { userId: user.id, role: user.role },
      process.env.JWT_SECRET,
      { expiresIn: '7d' }
    );

    res.json({
      success: true,
      message: 'Phone number verified successfully',
      token,
      user
    });

  } catch (error) {
    console.error('Verify OTP error:', error.message);
    res.status(500).json({
      success: false,
      message: 'OTP verification failed'
    });
  }
};

module.exports = {
  sendOtp,
  verifyOtp
};