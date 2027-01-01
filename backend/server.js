const express = require('express');
const dotenv = require('dotenv');
const http = require('http');
const path = require('path');

// ==========================================
// LOAD ENVIRONMENT VARIABLES
// ==========================================

const envResult = dotenv.config({
  path: path.join(__dirname, '.env'),
});

if (envResult.error) {
  console.error('Backend .env file could not be loaded.');
} else {
  console.log('Backend environment variables loaded.');
}

// ==========================================
// IMPORT SERVICES
// ==========================================

const pool = require('./db');
const initializeSocket = require('./socket');

const app = express();
const server = http.createServer(app);

const PORT = process.env.PORT || 5000;

// ==========================================
// CHECK CLOUDINARY CONFIGURATION
// ==========================================

const cloudinaryReady = Boolean(
  process.env.CLOUDINARY_CLOUD_NAME &&
  process.env.CLOUDINARY_API_KEY &&
  process.env.CLOUDINARY_API_SECRET
);

console.log(
  cloudinaryReady
    ? 'Cloudinary configuration: READY'
    : 'Cloudinary configuration: MISSING'
);

// ==========================================
// MIDDLEWARE
// ==========================================

app.use(express.json({ limit: '10mb' }));

app.use(
  express.urlencoded({
    extended: true,
    limit: '10mb',
  })
);

// ==========================================
// EXISTING API ROUTES
// ==========================================

app.use('/api/auth', require('./routes/auth_routes'));
app.use('/api/home', require('./routes/home_routes'));
app.use('/api/livekit', require('./routes/livekit_routes'));

// ==========================================
// CHAT API ROUTES
// ==========================================

app.use('/api/chat', require('./routes/chat_routes'));

// ==========================================
// PROFILE API ROUTES
// ==========================================

app.use('/api/profile', require('./routes/profile_routes'));

// ==========================================
// ROOT ROUTE
// ==========================================

app.get('/', (req, res) => {
  res.status(200).json({
    success: true,
    message: 'SYSTEM LIVE API is running',
    version: '1.0.0',
  });
});

// ==========================================
// SERVER HEALTH
// ==========================================

app.get('/api/health', (req, res) => {
  res.status(200).json({
    success: true,
    message: 'SYSTEM LIVE backend is healthy',
    status: 'running',
    socket: 'enabled',
    cloudinary: cloudinaryReady ? 'configured' : 'missing',
  });
});

// ==========================================
// DATABASE HEALTH
// ==========================================

app.get('/api/db-health', async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT NOW() AS database_time'
    );

    res.status(200).json({
      success: true,
      message: 'PostgreSQL connected successfully',
      database: 'system_live',
      time: result.rows[0].database_time,
    });
  } catch (error) {
    console.error(
      'Database health error:',
      error.message
    );

    res.status(500).json({
      success: false,
      message: 'Database connection failed',
    });
  }
});

// ==========================================
// CHAT DATABASE HEALTH
// ==========================================

app.get('/api/chat-health', async (req, res) => {
  try {
    const result = await pool.query(`
      SELECT
        to_regclass('public.chat_conversations') AS conversations,
        to_regclass('public.chat_participants') AS participants,
        to_regclass('public.chat_messages') AS messages,
        to_regclass('public.chat_message_reads') AS message_reads
    `);

    const tables = result.rows[0];

    const ready = Object.values(tables).every(
      (value) => value !== null
    );

    res.status(ready ? 200 : 500).json({
      success: ready,
      message: ready
        ? 'All Chat database tables are ready'
        : 'Some Chat database tables are missing',
      tables,
    });
  } catch (error) {
    console.error(
      'Chat database health error:',
      error.message
    );

    res.status(500).json({
      success: false,
      message: 'Chat database health check failed',
    });
  }
});

// ==========================================
// 404 ROUTE
// ==========================================

app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: 'API endpoint not found',
    path: req.originalUrl,
  });
});

// ==========================================
// GLOBAL ERROR HANDLER
// ==========================================

app.use((error, req, res, next) => {
  console.error('SYSTEM LIVE server error:', error);

  if (res.headersSent) {
    return next(error);
  }

  res.status(500).json({
    success: false,
    message: 'Internal server error',
  });
});

// ==========================================
// SOCKET.IO INITIALIZATION
// ==========================================

const io = initializeSocket(server);

app.set('io', io);

// ==========================================
// START SERVER
// ==========================================

server.listen(PORT, '0.0.0.0', () => {
  console.log('');
  console.log('======================================');
  console.log('       SYSTEM LIVE BACKEND');
  console.log('======================================');
  console.log(` Server Port : ${PORT}`);
  console.log(' Auth API    : /api/auth');
  console.log(' Home API    : /api/home');
  console.log(' LiveKit API : /api/livekit');
  console.log(' Chat API    : /api/chat');
  console.log(' Profile API : /api/profile');
  console.log(' Socket.IO   : ENABLED');
  console.log(' PostgreSQL  : CONFIGURED');
  console.log(
    ` Cloudinary  : ${cloudinaryReady ? 'READY' : 'MISSING'}`
  );
  console.log('======================================');
  console.log(' SYSTEM LIVE SERVER STARTED');
  console.log('======================================');
  console.log('');
});

// ==========================================
// GRACEFUL SHUTDOWN
// ==========================================

async function shutdown(signal) {
  console.log(`${signal} received. Closing server...`);

  server.close(async () => {
    try {
      await pool.end();
      console.log('PostgreSQL pool closed.');
    } catch (error) {
      console.error(
        'Database shutdown error:',
        error.message
      );
    }

    process.exit(0);
  });

  setTimeout(() => {
    console.error('Forced server shutdown.');
    process.exit(1);
  }, 10000).unref();
}

process.on('SIGINT', () => shutdown('SIGINT'));
process.on('SIGTERM', () => shutdown('SIGTERM'));

// ==========================================
// EXPORTS
// ==========================================

module.exports = {
  app,
  server,
  io,
};