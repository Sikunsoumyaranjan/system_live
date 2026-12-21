const pool = require('../db');

// GET /api/home
const getHome = async (req, res) => {
  try {
    // 1. Load active promotional banners
    const bannersQuery = pool.query(`
      SELECT
        id,
        title,
        image_url,
        action_text
      FROM banners
      WHERE is_active = TRUE
      ORDER BY sort_order ASC, id ASC
    `);

    // 2. Load active categories
    const categoriesQuery = pool.query(`
      SELECT
        id,
        name,
        icon
      FROM categories
      WHERE is_active = TRUE
      ORDER BY sort_order ASC, id ASC
    `);

    // 3. Load trending creators
    const creatorsQuery = pool.query(`
      SELECT
        id,
        full_name,
        profile_image,
        is_verified
      FROM users
      WHERE role = 'creator'
        AND is_active = TRUE
      ORDER BY is_verified DESC, id DESC
      LIMIT 12
    `);

    // 4. Load active live rooms with host information
    const liveRoomsQuery = pool.query(`
      SELECT
        lr.id,
        lr.title,
        lr.thumbnail_url,
        lr.viewer_count,
        lr.host_id,
        u.full_name AS host_name,
        u.profile_image AS host_image,
        u.is_verified AS host_verified
      FROM live_rooms lr
      LEFT JOIN users u
        ON u.id = lr.host_id::BIGINT
      WHERE lr.is_live = TRUE
        AND u.is_active = TRUE
      ORDER BY lr.viewer_count DESC, lr.id DESC
      LIMIT 20
    `);

    // Execute all queries together
    const [
      bannersResult,
      categoriesResult,
      creatorsResult,
      liveRoomsResult
    ] = await Promise.all([
      bannersQuery,
      categoriesQuery,
      creatorsQuery,
      liveRoomsQuery
    ]);

    // Send response
    res.status(200).json({
      success: true,
      message: 'SYSTEM LIVE Home data loaded successfully',

      data: {
        banners: bannersResult.rows,
        categories: categoriesResult.rows,
        trendingCreators: creatorsResult.rows,
        liveRooms: liveRoomsResult.rows
      }
    });

  } catch (error) {
    console.error('Home API error:', error);

    res.status(500).json({
      success: false,
      message: 'Unable to load home data'
    });
  }
};

module.exports = {
  getHome
};