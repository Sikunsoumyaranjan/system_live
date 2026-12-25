const { AccessToken } = require('livekit-server-sdk');

const createRoomToken = async (req, res) => {
  try {
    const { roomName, participantName } = req.body;

    if (!roomName || !participantName) {
      return res.status(400).json({
        success: false,
        message: 'Room name and participant name are required',
      });
    }

    const apiKey = process.env.LIVEKIT_API_KEY;
    const apiSecret = process.env.LIVEKIT_API_SECRET;

    if (!apiKey || !apiSecret) {
      return res.status(500).json({
        success: false,
        message: 'LiveKit credentials are not configured',
      });
    }

    const token = new AccessToken(apiKey, apiSecret, {
      identity: participantName,
      ttl: '1h',
    });

    token.addGrant({
      roomJoin: true,
      room: roomName,
      canPublish: true,
      canSubscribe: true,
      canPublishData: true,
    });

    const jwt = await token.toJwt();

    return res.status(200).json({
      success: true,
      message: 'LiveKit token generated successfully',
      data: {
        token: jwt,
        roomName,
        serverUrl: process.env.LIVEKIT_URL,
      },
    });
  } catch (error) {
    console.error('LiveKit token error:', error);

    return res.status(500).json({
      success: false,
      message: 'Failed to generate LiveKit token',
    });
  }
};

module.exports = { createRoomToken };