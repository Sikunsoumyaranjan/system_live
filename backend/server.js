const express = require('express');
const dotenv = require('dotenv');

// Load environment variables
dotenv.config();

// Database connection
const pool = require('./db');

// Routes
const livekitRoutes = require('./routes/livekit_routes');

const app = express();

// Middleware
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Port
const PORT = process.env.PORT || 5000;

// =====================================
// EXISTING API ROUTES
// =====================================

// Authentication routes
app.use('/api/auth', require('./routes/auth_routes'));

// Home routes
app.use('/api/home', require('./routes/home_routes'));

// LiveKit routes
app.use('/api/livekit', livekitRoutes);

// =====================================
// ROOT API
// =====================================

app.get('/', (req, res) => {
  res.json({
    success: true,
    message: 'SYSTEM LIVE API is working!',
  });
});

// =====================================
// BACKEND HEALTH CHECK
// =====================================

app.get('/api/health', (req, res) => {
  res.json({
    success: true,
    message: 'SYSTEM LIVE backend is healthy',
    status: 'running',
  });
});

// =====================================
// POSTGRESQL HEALTH CHECK
// =====================================

app.get('/api/db-health', async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT NOW() AS database_time'
    );

    res.json({
      success: true,
      message: 'SYSTEM LIVE PostgreSQL connected!',
      database: 'system_live',
      time: result.rows[0].database_time,
    });
  } catch (error) {
    console.error('Database error:', error.message);

    res.status(500).json({
      success: false,
      message: 'Database connection failed',
    });
  }
});

// =====================================
// 404 HANDLER
// =====================================

app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: 'API route not found',
  });
});

// =====================================
// GLOBAL ERROR HANDLER
// =====================================

app.use((error, req, res, next) => {
  console.error('Server error:', error);

  res.status(500).json({
    success: false,
    message: 'Internal server error',
  });
});

// =====================================
// START SERVER
// =====================================

app.listen(PORT, '0.0.0.0', () => {
  console.log('================================');
  console.log(' SYSTEM LIVE BACKEND STARTED');
  console.log(` PORT: ${PORT}`);
  console.log(' LIVEKIT ROUTE: /api/livekit');
  console.log('================================');
});