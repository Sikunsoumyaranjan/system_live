const pool = require('../db');

// ==========================================
// GET ALL CONVERSATIONS
// GET /api/chat/conversations
// ==========================================

exports.getConversations = async (req, res) => {
  try {
    const userId = req.user.userId;

    const result = await pool.query(
      `
      SELECT
        c.id AS conversation_id,
        c.conversation_type,
        c.title,
        c.updated_at,

        CASE
          WHEN c.conversation_type = 'group'
            THEN c.title
          ELSE other_user.full_name
        END AS display_name,

        other_user.id AS other_user_id,
        other_user.profile_image AS profile_image,

        last_message.message_text AS last_message,
        last_message.created_at AS last_message_time,

        (
          SELECT COUNT(*)
          FROM chat_messages unread
          WHERE unread.conversation_id = c.id
            AND unread.sender_id != $1
            AND unread.is_deleted = FALSE
            AND unread.created_at > COALESCE(
              my_participant.last_read_at,
              my_participant.joined_at
            )
        ) AS unread_count

      FROM chat_conversations c

      INNER JOIN chat_participants my_participant
        ON my_participant.conversation_id = c.id
       AND my_participant.user_id = $1
       AND my_participant.is_active = TRUE

      LEFT JOIN LATERAL (
        SELECT
          u.id,
          u.full_name,
          u.profile_image
        FROM chat_participants cp
        INNER JOIN users u ON u.id = cp.user_id
        WHERE cp.conversation_id = c.id
          AND cp.user_id != $1
          AND cp.is_active = TRUE
        ORDER BY cp.joined_at ASC
        LIMIT 1
      ) other_user ON TRUE

      LEFT JOIN LATERAL (
        SELECT
          m.message_text,
          m.created_at
        FROM chat_messages m
        WHERE m.conversation_id = c.id
          AND m.is_deleted = FALSE
        ORDER BY m.created_at DESC, m.id DESC
        LIMIT 1
      ) last_message ON TRUE

      ORDER BY c.updated_at DESC
      `,
      [userId]
    );

    return res.status(200).json({
      success: true,
      data: result.rows,
    });
  } catch (error) {
    console.error('Get conversations error:', error);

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

exports.createConversation = async (req, res) => {
  const client = await pool.connect();

  try {
    const currentUserId = req.user.userId;
    const recipientId = Number(req.body.userId);

    if (
      !Number.isSafeInteger(recipientId) ||
      recipientId <= 0
    ) {
      return res.status(400).json({
        success: false,
        message: 'Valid recipient user ID is required',
      });
    }

    if (Number(recipientId) === Number(currentUserId)) {
      return res.status(400).json({
        success: false,
        message: 'You cannot create a conversation with yourself',
      });
    }

    await client.query('BEGIN');

    const userCheck = await client.query(
      `
      SELECT id
      FROM users
      WHERE id = $1
      `,
      [recipientId]
    );

    if (userCheck.rowCount === 0) {
      await client.query('ROLLBACK');

      return res.status(404).json({
        success: false,
        message: 'Recipient user not found',
      });
    }

    // Check for an existing direct conversation.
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
      [currentUserId, recipientId]
    );

    if (existing.rowCount > 0) {
      await client.query('COMMIT');

      return res.status(200).json({
        success: true,
        message: 'Conversation already exists',
        data: {
          conversation_id: existing.rows[0].id,
        },
      });
    }

    // Create conversation.
    const conversationResult = await client.query(
      `
      INSERT INTO chat_conversations (
        conversation_type,
        created_by
      )
      VALUES ('direct', $1)
      RETURNING id, conversation_type, created_at
      `,
      [currentUserId]
    );

    const conversation = conversationResult.rows[0];

    // Add both participants.
    await client.query(
      `
      INSERT INTO chat_participants (
        conversation_id,
        user_id,
        is_active
      )
      VALUES
        ($1, $2, TRUE),
        ($1, $3, TRUE)
      `,
      [
        conversation.id,
        currentUserId,
        recipientId,
      ]
    );

    await client.query('COMMIT');

    return res.status(201).json({
      success: true,
      message: 'Conversation created successfully',
      data: {
        conversation_id: conversation.id,
        conversation_type: conversation.conversation_type,
      },
    });
  } catch (error) {
    await client.query('ROLLBACK');

    console.error('Create conversation error:', error);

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

exports.getMessages = async (req, res) => {
  try {
    const userId = req.user.userId;
    const conversationId = Number(req.params.id);

    const limit = Math.min(
      Math.max(Number(req.query.limit) || 50, 1),
      100
    );

    const beforeId = req.query.beforeId
      ? Number(req.query.beforeId)
      : null;

    if (
      !Number.isSafeInteger(conversationId) ||
      conversationId <= 0
    ) {
      return res.status(400).json({
        success: false,
        message: 'Invalid conversation ID',
      });
    }

    if (
      beforeId !== null &&
      (!Number.isSafeInteger(beforeId) || beforeId <= 0)
    ) {
      return res.status(400).json({
        success: false,
        message: 'Invalid message cursor',
      });
    }

    // Verify conversation membership.
    const membership = await pool.query(
      `
      SELECT 1
      FROM chat_participants
      WHERE conversation_id = $1
        AND user_id = $2
        AND is_active = TRUE
      `,
      [conversationId, userId]
    );

    if (membership.rowCount === 0) {
      return res.status(403).json({
        success: false,
        message: 'You are not a member of this conversation',
      });
    }

    const result = await pool.query(
      `
      SELECT
        m.id,
        m.conversation_id,
        m.sender_id,
        m.message_type,
        m.message_text,
        m.media_url,
        m.is_deleted,
        m.created_at,

        u.full_name AS sender_name,
        u.profile_image AS sender_image

      FROM chat_messages m

      INNER JOIN users u
        ON u.id = m.sender_id

      WHERE m.conversation_id = $1
        AND (
          $2::BIGINT IS NULL
          OR m.id < $2
        )

      ORDER BY m.id DESC
      LIMIT $3
      `,
      [conversationId, beforeId, limit]
    );

    // Return chronological order for the Flutter ListView.
    const messages = result.rows.reverse().map((message) => ({
      ...message,
      message_text: message.is_deleted
        ? 'This message was deleted'
        : message.message_text,
    }));

    return res.status(200).json({
      success: true,
      data: messages,
    });
  } catch (error) {
    console.error('Get messages error:', error);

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

exports.sendMessage = async (req, res) => {
  try {
    const userId = req.user.userId;
    const conversationId = Number(req.params.id);

    const messageText =
      typeof req.body.messageText === 'string'
        ? req.body.messageText.trim()
        : '';

    if (
      !Number.isSafeInteger(conversationId) ||
      conversationId <= 0
    ) {
      return res.status(400).json({
        success: false,
        message: 'Invalid conversation ID',
      });
    }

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

    // Verify sender membership.
    const membership = await pool.query(
      `
      SELECT 1
      FROM chat_participants
      WHERE conversation_id = $1
        AND user_id = $2
        AND is_active = TRUE
      `,
      [conversationId, userId]
    );

    if (membership.rowCount === 0) {
      return res.status(403).json({
        success: false,
        message: 'You are not a member of this conversation',
      });
    }

    // Save message to PostgreSQL.
    const result = await pool.query(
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
        is_deleted,
        created_at
      `,
      [
        conversationId,
        userId,
        messageText,
      ]
    );

    const message = result.rows[0];

    // Update conversation activity.
    await pool.query(
      `
      UPDATE chat_conversations
      SET updated_at = NOW()
      WHERE id = $1
      `,
      [conversationId]
    );

    // Include sender information in the event.
    const senderResult = await pool.query(
      `
      SELECT
        full_name AS sender_name,
        profile_image AS sender_image
      FROM users
      WHERE id = $1
      `,
      [userId]
    );

    const completeMessage = {
      ...message,
      sender_name: senderResult.rows[0]?.sender_name ?? '',
      sender_image: senderResult.rows[0]?.sender_image ?? null,
    };

    // Broadcast to all connected members of this conversation.
    const io = req.app.get('io');

    if (io) {
      io.to(`conversation:${conversationId}`).emit(
        'new-message',
        completeMessage
      );
    }

    return res.status(201).json({
      success: true,
      message: 'Message sent successfully',
      data: completeMessage,
    });
  } catch (error) {
    console.error('Send message error:', error);

    return res.status(500).json({
      success: false,
      message: 'Unable to send message',
    });
  }
};

// ==========================================
// MARK CONVERSATION AS READ
// PUT /api/chat/conversations/:id/read
// ==========================================

exports.markAsRead = async (req, res) => {
  try {
    const userId = req.user.userId;
    const conversationId = Number(req.params.id);

    if (
      !Number.isSafeInteger(conversationId) ||
      conversationId <= 0
    ) {
      return res.status(400).json({
        success: false,
        message: 'Invalid conversation ID',
      });
    }

    const result = await pool.query(
      `
      UPDATE chat_participants
      SET last_read_at = NOW()
      WHERE conversation_id = $1
        AND user_id = $2
        AND is_active = TRUE
      RETURNING conversation_id
      `,
      [conversationId, userId]
    );

    if (result.rowCount === 0) {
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
    console.error('Mark as read error:', error);

    return res.status(500).json({
      success: false,
      message: 'Unable to mark conversation as read',
    });
  }
};