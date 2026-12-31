const jwt = require('jsonwebtoken');
const { Server } = require('socket.io');
const pool = require('./db');

function initializeSocket(server) {
  const io = new Server(server, {
    cors: {
      origin: '*',
      methods: ['GET', 'POST'],
    },
    transports: ['websocket', 'polling'],
  });

  // Authenticate every socket connection.
  io.use((socket, next) => {
    try {
      const token =
        socket.handshake.auth?.token;

      if (!token) {
        return next(
          new Error('Authentication token required')
        );
      }

      if (!process.env.JWT_SECRET) {
        return next(
          new Error('JWT_SECRET is not configured')
        );
      }

      const decoded = jwt.verify(
        token,
        process.env.JWT_SECRET
      );

      if (!decoded.userId) {
        return next(
          new Error('Invalid user information')
        );
      }

      socket.user = {
        userId: decoded.userId,
        role: decoded.role,
      };

      next();
    } catch (error) {
      next(new Error('Invalid or expired token'));
    }
  });

  io.on('connection', (socket) => {
    const userId = socket.user.userId;

    // Private room for this authenticated user.
    socket.join(`user:${userId}`);

    console.log(`Chat user connected: ${userId}`);

    // Join a conversation only after checking membership.
    socket.on('join-conversation', async (data, callback) => {
      try {
        const conversationId = Number(
          data?.conversationId
        );

        if (
          !Number.isSafeInteger(conversationId) ||
          conversationId <= 0
        ) {
          throw new Error('Invalid conversation ID');
        }

        const result = await pool.query(
          `SELECT 1
           FROM chat_participants
           WHERE conversation_id = $1
             AND user_id = $2
             AND is_active = TRUE
           LIMIT 1`,
          [conversationId, userId]
        );

        if (result.rowCount === 0) {
          throw new Error(
            'You are not a member of this conversation'
          );
        }

        socket.join(`conversation:${conversationId}`);

        if (typeof callback === 'function') {
          callback({
            success: true,
            conversationId,
          });
        }
      } catch (error) {
        if (typeof callback === 'function') {
          callback({
            success: false,
            message: error.message,
          });
        }
      }
    });

    // Leave a conversation room.
    socket.on('leave-conversation', (data) => {
      const conversationId = Number(
        data?.conversationId
      );

      if (
        Number.isSafeInteger(conversationId) &&
        conversationId > 0
      ) {
        socket.leave(`conversation:${conversationId}`);
      }
    });

    socket.on('disconnect', (reason) => {
      console.log(
        `Chat user disconnected: ${userId}`,
        reason
      );
    });
  });

  return io;
}

module.exports = initializeSocket;