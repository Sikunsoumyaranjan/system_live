const express = require('express');
const router = express.Router();

const chatController = require('../controllers/chat_controller');
const authMiddleware = require('../middleware/auth_middleware');

// All chat routes require authentication.
router.use(authMiddleware);

// Conversation list
router.get(
  '/conversations',
  chatController.getConversations
);

// Create or open direct conversation
router.post(
  '/conversations',
  chatController.createConversation
);

// Get conversation messages
router.get(
  '/conversations/:id/messages',
  chatController.getMessages
);

// Send a message
router.post(
  '/conversations/:id/messages',
  chatController.sendMessage
);

// Mark conversation as read
router.put(
  '/conversations/:id/read',
  chatController.markAsRead
);

module.exports = router;