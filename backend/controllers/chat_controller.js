const pool = require('../db');

// ==========================================
// GET USER CONVERSATIONS
// GET /api/chat/conversations
// ==========================================

const getConversations = async (req, res) => {
  try {
    const userId = req.user.userId;

    const result = await pool.query(
      `
      SELECT
        c.id,
        c.conversation_type,
        c.title,
        c.created_at,
        c.updated_at,

        CASE
          WHEN c.conversation_type = 'group'
          THEN c.title
          ELSE other_user.full_name
        END AS display_name,

        other_user.id AS other_user_id,
        other_user.profile_image AS other_user_image,

        last_message.message_text AS last_message,
        last_message.message_type AS last_message_type,
        last_message.created_at AS last_message_time,
        last_message.sender_id AS last_message_sender_id,

        COALESCE(unread.count, 0)::INTEGER AS unread_count

      FROM chat_conversations c

      INNER JOIN chat_participants me
        ON me.conversation_id = c.id
       AND me.user_id = $1
       AND me.is_active = TRUE

      LEFT JOIN LATERAL (
        SELECT
          u.id,
          u.full_name,
          u.profile_image
        FROM chat_participants cp
        INNER JOIN users u ON u.id = cp.user_id
        WHERE cp.conversation_id = c.id
          AND cp.user_id <> $1
          AND cp.is_active = TRUE
        ORDER BY cp.joined_at ASC
        LIMIT 1
      ) other_user ON TRUE

      LEFT JOIN LATERAL (
        SELECT
          m.message_text,
          m.message_type,
          m.created_at,
          m.sender_id
        FROM chat_messages m
        WHERE m.conversation_id = c.id
          AND m.is_deleted = FALSE
        ORDER BY m.created_at DESC, m.id DESC
        LIMIT 1
      ) last_message ON TRUE

      LEFT JOIN LATERAL (
        SELECT COUNT(*) AS count
        FROM chat_messages m
        WHERE m.conversation_id = c.id
          AND m.sender_id <> $1
          AND m.is_deleted = FALSE
          AND (
            me.last_read_at IS NULL
            OR m.created_at > me.last_read_at
          )
      ) unread ON TRUE

      ORDER BY
        COALESCE(last_message.created_at, c.updated_at) DESC,
        c.id DESC
      `,
      [userId]
    );

    return res.status(200).json({
      success: true,
      message: 'Conversations loaded successfully',
      data: result.rows,
    });
  } catch (error) {
    console.error('Get conversations error:', error.message);

    return res.status(500).json({
      success: false,
      message: 'Unable to load conversations',
    });
  }
};


// ==========================================
// CREATE OR OPEN DIRECT CONVERSATION
// POST /api/chat/conversations
// ==========================================

const createConversation = async (req, res) => {
  const client = await pool.connect();

  try {
    const userId = req.user.userId;
    const targetUserId = Number(req.body.userId);

    if (
      !Number.isSafeInteger(targetUserId) ||
      targetUserId <= 0
    ) {
      return res.status(400).json({
        success: false,
        message: 'Valid recipient userId is required',
      });
    }

    if (String(userId) === String(targetUserId)) {
      return res.status(400).json({
        success: false,
        message: 'You cannot start a conversation with yourself',
      });
    }

    const target = await client.query(
      `
      SELECT id, full_name, profile_image
      FROM users
      WHERE id = $1
        AND is_active = TRUE
      `,
      [targetUserId]
    );

    if (target.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Recipient not found',
      });
    }

    await client.query('BEGIN');

    // Lock the current user's row to reduce duplicate
    // direct-conversation creation.
    await client.query(
      'SELECT id FROM users WHERE id = $1 FOR UPDATE',
      [userId]
    );

    const existing = await client.query(
      `
      SELECT c.id
      FROM chat_conversations c

      INNER JOIN chat_participants p1
        ON p1.conversation_id = c.id
       AND p1.user_id = $1
       AND p1.is_active = TRUE

      INNER JOIN chat_participants p2
        ON p2.conversation_id = c.id
       AND p2.user_id = $2
       AND p2.is_active = TRUE

      WHERE c.conversation_type = 'direct'

        AND (
          SELECT COUNT(*)
          FROM chat_participants cp
          WHERE cp.conversation_id = c.id
            AND cp.is_active = TRUE
        ) = 2

      LIMIT 1
      `,
      [userId, targetUserId]
    );

    if (existing.rows.length > 0) {
      await client.query('COMMIT');

      return res.status(200).json({
        success: true,
        message: 'Existing conversation opened',
        data: {
          conversationId: existing.rows[0].id,
        },
      });
    }

    const conversation = await client.query(
      `
      INSERT INTO chat_conversations (
        conversation_type,
        created_by
      )
      VALUES ('direct', $1)
      RETURNING id
      `,
      [userId]
    );

    const conversationId = conversation.rows[0].id;

    await client.query(
      `
      INSERT INTO chat_participants (
        conversation_id,
        user_id
      )
      VALUES
        ($1, $2),
        ($1, $3)
      `,
      [conversationId, userId, targetUserId]
    );

    await client.query('COMMIT');

    return res.status(201).json({
      success: true,
      message: 'Conversation created successfully',
      data: {
        conversationId,
        recipient: target.rows[0],
      },
    });
  } catch (error) {
    await client.query('ROLLBACK');

    console.error('Create conversation error:', error.message);

    return res.status(500).json({
      success: false,
      message: 'Unable to create conversation',
    });
  } finally {
    client.release();
  }
};


// ==========================================
// GET MESSAGE HISTORY
// GET /api/chat/conversations/:id/messages
// ==========================================

const getMessages = async (req, res) => {
  try {
    const userId = req.user.userId;
    const conversationId = req.params.id;

    const membership = await pool.query(
      `
      SELECT id
      FROM chat_participants
      WHERE conversation_id = $1
        AND user_id = $2
        AND is_active = TRUE
      `,
      [conversationId, userId]
    );

    if (membership.rows.length === 0) {
      return res.status(403).json({
        success: false,
        message: 'You are not a participant in this conversation',
      });
    }

    const limit = Math.min(
      Math.max(Number(req.query.limit) || 50, 1),
      100
    );

    const beforeId = req.query.beforeId
      ? Number(req.query.beforeId)
      : null;

    const result = await pool.query(
      `
      SELECT
        m.id,
        m.conversation_id,
        m.sender_id,
        m.message_type,
        m.message_text,
        m.media_url,
        m.created_at,
        u.full_name AS sender_name,
        u.profile_image AS sender_image

      FROM chat_messages m

      INNER JOIN users u
        ON u.id = m.sender_id

      WHERE m.conversation_id = $1
        AND m.is_deleted = FALSE
        AND (
          $2::BIGINT IS NULL
          OR m.id < $2
        )

      ORDER BY m.id DESC
      LIMIT $3
      `,
      [conversationId, beforeId, limit]
    );

    return res.status(200).json({
      success: true,
      data: result.rows.reverse(),
    });
  } catch (error) {
    console.error('Get messages error:', error.message);

    return res.status(500).json({
      success: false,
      message: 'Unable to load messages',
    });
  }
};


// ==========================================
// SEND TEXT MESSAGE
// POST /api/chat/conversations/:id/messages
// ==========================================

const sendMessage = async (req, res) => {
  const client = await pool.connect();

  try {
    const userId = req.user.userId;
    const conversationId = req.params.id;

    const messageText =
      typeof req.body.messageText === 'string'
        ? req.body.messageText.trim()
        : '';

    if (!messageText) {
      return res.status(400).json({
        success: false,
        message: 'Message cannot be empty',
      });
    }

    if (messageText.length > 5000) {
      return res.status(400).json({
        success: false,
        message: 'Message cannot exceed 5000 characters',
      });
    }

    await client.query('BEGIN');

    const membership = await client.query(
      `
      SELECT id
      FROM chat_participants
      WHERE conversation_id = $1
        AND user_id = $2
        AND is_active = TRUE
      FOR UPDATE
      `,
      [conversationId, userId]
    );

    if (membership.rows.length === 0) {
      await client.query('ROLLBACK');

      return res.status(403).json({
        success: false,
        message: 'You cannot send messages to this conversation',
      });
    }

    const result = await client.query(
      `
      INSERT INTO chat_messages (
        conversation_id,
        sender_id,
        message_type,
        message_text
      )
      VALUES ($1, $2, 'text', $3)

      RETURNING
        id,
        conversation_id,
        sender_id,
        message_type,
        message_text,
        media_url,
        created_at
      `,
      [conversationId, userId, messageText]
    );

    await client.query(
      `
      UPDATE chat_conversations
      SET updated_at = NOW()
      WHERE id = $1
      `,
      [conversationId]
    );

    await client.query('COMMIT');

    return res.status(201).json({
      success: true,
      message: 'Message sent successfully',
      data: result.rows[0],
    });
  } catch (error) {
    await client.query('ROLLBACK');

    console.error('Send message error:', error.message);

    return res.status(500).json({
      success: false,
      message: 'Unable to send message',
    });
  } finally {
    client.release();
  }
};


// ==========================================
// MARK CONVERSATION AS READ
// PUT /api/chat/conversations/:id/read
// ==========================================

const markAsRead = async (req, res) => {
  try {
    const userId = req.user.userId;
    const conversationId = req.params.id;

    const result = await pool.query(
      `
      UPDATE chat_participants
      SET last_read_at = NOW()
      WHERE conversation_id = $1
        AND user_id = $2
        AND is_active = TRUE
      RETURNING id
      `,
      [conversationId, userId]
    );

    if (result.rows.length === 0) {
      return res.status(403).json({
        success: false,
        message: 'Conversation not found or access denied',
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Conversation marked as read',
    });
  } catch (error) {
    console.error('Mark read error:', error.message);

    return res.status(500).json({
      success: false,
      message: 'Unable to mark conversation as read',
    });
  }
};


module.exports = {
  getConversations,
  createConversation,
  getMessages,
  sendMessage,
  markAsRead,
};