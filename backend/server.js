const express = require('express');
require('dotenv').config();

const pool = require('./db');

const app = express();

// Middleware
app.use(express.json());

// Port
const PORT = process.env.PORT || 5000;

// Authentication routes
app.use('/api/auth', require('./routes/auth_routes'));

app.use('/api/home', require('./routes/home_routes'));

// Root API
app.get('/', (req, res) => {
  res.json({
    success: true,
    message: 'SYSTEM LIVE API is working!'
  });
});

// Backend health check
app.get('/api/health', (req, res) => {
  res.json({
    success: true,
    message: 'SYSTEM LIVE backend is healthy',
    status: 'running'
  });
});

// PostgreSQL health check
app.get('/api/db-health', async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT NOW() AS database_time'
    );

    res.json({
      success: true,
      message: 'SYSTEM LIVE PostgreSQL connected!',
      database: 'system_live',
      time: result.rows[0].database_time
    });

  } catch (error) {
    console.error('Database error:', error.message);

    res.status(500).json({
      success: false,
      message: 'Database connection failed'
    });
  }
});

// Start server
app.listen(PORT, '0.0.0.0', () => {
  console.log(`SYSTEM LIVE API running on port ${PORT}`);
});