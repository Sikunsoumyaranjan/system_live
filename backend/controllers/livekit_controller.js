const { randomUUID } = require('node:crypto');
const {
  AccessToken,
  RoomServiceClient,
  TrackSource,
} = require('livekit-server-sdk');

const roomPrefix = 'system-live-';
const hostIdentity = 'host';
const maxCoverBytes = 160 * 1024;

function liveKitConfig() {
  const { LIVEKIT_URL: serverUrl, LIVEKIT_API_KEY: key, LIVEKIT_API_SECRET: secret } = process.env;
  if (!serverUrl || !key || !secret) throw new Error('LiveKit is not configured');
  const rooms = new RoomServiceClient(serverUrl.replace(/^ws/, 'http'), key, secret, {
    requestTimeout: 8,
  });
  return { serverUrl, key, secret, rooms };
}

function decodeCover(encoded) {
  if (typeof encoded !== 'string' || encoded.length > Math.ceil(maxCoverBytes / 3) * 4) {
    return null;
  }
  const buffer = Buffer.from(encoded, 'base64');
  if (buffer.length > maxCoverBytes) return null;

  let contentType;
  if (buffer.subarray(0, 3).toString('hex') === 'ffd8ff') contentType = 'image/jpeg';
  if (buffer.subarray(0, 8).toString('hex') === '89504e470d0a1a0a') contentType = 'image/png';
  if (buffer.toString('ascii', 0, 4) === 'RIFF' && buffer.toString('ascii', 8, 12) === 'WEBP') {
    contentType = 'image/webp';
  }
  return contentType ? { buffer, contentType } : null;
}

function roomDetails(room) {
  if (!room?.name.startsWith(roomPrefix)) return null;
  try {
    const metadata = JSON.parse(room.metadata);
    return typeof metadata?.title === 'string' ? metadata : null;
  } catch {
    return null;
  }
}

async function activeHost(rooms, roomName, audioOnly) {
  try {
    const participant = await rooms.getParticipant(roomName, hostIdentity);
    const source = audioOnly ? TrackSource.MICROPHONE : TrackSource.CAMERA;
    return participant.tracks.some((track) => track.source === source) ? participant : null;
  } catch (error) {
    if (error.status === 404 || error.code === 'not_found') return null;
    throw error;
  }
}

async function hostToken(req, res) {
  const title = typeof req.body?.title === 'string' ? req.body.title.trim() : '';
  const audioOnly = req.body?.audioOnly === true;
  const cover = req.body?.cover;
  if (!title || title.length > 200 || (cover != null && !decodeCover(cover))) {
    return res.status(400).json({ success: false, message: 'Invalid live title or cover photo' });
  }

  const { serverUrl, key, secret, rooms } = liveKitConfig();
  const roomName = `${roomPrefix}${randomUUID()}`;
  const name = 'System Live Host';
  await rooms.createRoom({
    name: roomName,
    emptyTimeout: 45,
    departureTimeout: 15,
    metadata: JSON.stringify({ title, audioOnly, name, cover }),
  });

  const token = new AccessToken(key, secret, { identity: hostIdentity, name, ttl: '5m' });
  token.addGrant({
    roomJoin: true,
    room: roomName,
    canPublish: true,
    canSubscribe: false,
    canPublishData: false,
    canPublishSources: audioOnly
      ? [TrackSource.MICROPHONE]
      : [TrackSource.CAMERA, TrackSource.MICROPHONE],
  });
  return res.json({ success: true, data: { token: await token.toJwt(), roomName, serverUrl } });
}

async function viewerToken(req, res) {
  const { roomName } = req.body ?? {};
  if (typeof roomName !== 'string' || !roomName.startsWith(roomPrefix)) {
    return res.status(400).json({ success: false, message: 'A live room is required' });
  }

  const { serverUrl, key, secret, rooms } = liveKitConfig();
  const [room] = await rooms.listRooms([roomName]);
  const details = roomDetails(room);
  if (!details || !await activeHost(rooms, roomName, details.audioOnly)) {
    return res.status(404).json({ success: false, message: 'This live has ended' });
  }

  const id = randomUUID();
  const token = new AccessToken(key, secret, {
    identity: `viewer-${id}`,
    name: `Viewer ${id.slice(0, 4).toUpperCase()}`,
    ttl: '5m',
  });
  token.addGrant({
    roomJoin: true,
    room: roomName,
    canPublish: false,
    canSubscribe: true,
    canPublishData: true,
  });
  return res.json({ success: true, data: { token: await token.toJwt(), roomName, serverUrl } });
}

async function listLiveRooms(req, res) {
  const { rooms } = liveKitConfig();
  const candidates = (await rooms.listRooms())
    .filter((room) => room.numParticipants > 0 && room.name.startsWith(roomPrefix))
    .sort((first, second) => second.numParticipants - first.numParticipants)
    .slice(0, 20);

  const liveRooms = await Promise.all(candidates.map(async (room) => {
    const details = roomDetails(room);
    if (!details) return null;
    const host = await activeHost(rooms, room.name, details.audioOnly);
    if (!host) return null;

    return {
      room_name: room.name,
      host_name: details.name,
      title: details.title,
      type: details.audioOnly ? 'audio' : 'video',
      viewer_count: Math.max(0, room.numParticipants - 1),
      started_at: Number(host.joinedAt),
      has_cover: !!details.cover,
    };
  }));
  return res.json({ success: true, data: liveRooms.filter(Boolean) });
}

async function roomCover(req, res) {
  if (!req.params.roomName.startsWith(roomPrefix)) return res.sendStatus(404);
  const { rooms } = liveKitConfig();
  const [room] = await rooms.listRooms([req.params.roomName]);
  const cover = decodeCover(roomDetails(room)?.cover);
  if (!cover) return res.sendStatus(404);
  return res.type(cover.contentType).set('Cache-Control', 'private, max-age=60').send(cover.buffer);
}

module.exports = { hostToken, viewerToken, listLiveRooms, roomCover };
