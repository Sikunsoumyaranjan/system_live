import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:livekit_client/livekit_client.dart' as lk;
import 'package:system_live/modules/go_live/live_elapsed_timer.dart';
import 'package:system_live/modules/go_live/live_gift_activity.dart';
import 'package:system_live/modules/go_live/live_gift_leaderboard.dart';
import 'package:system_live/modules/go_live/live_gifts.dart';
import 'package:system_live/services/livekit_service.dart';

enum _ViewerState { joining, watching, reconnecting, ended, failed }

class LiveViewerScreen extends StatefulWidget {
  const LiveViewerScreen({
    super.key,
    required this.roomName,
    required this.hostName,
    required this.title,
    required this.cover,
    required this.audioOnly,
    this.startedAt,
  });

  final String? roomName;
  final String hostName;
  final String title;
  final String cover;
  final bool audioOnly;
  final DateTime? startedAt;

  @override
  State<LiveViewerScreen> createState() => _LiveViewerScreenState();
}

class _LiveViewerScreenState extends State<LiveViewerScreen> {
  static const _pink = Color(0xFFFF16AE);
  static const _glass = Color(0xA63D1747);

  final _liveKit = LiveKitService();
  final _message = TextEditingController();
  final _comments = <({String sender, String message})>[];
  final _gifts = LiveGiftActivity();
  final _previewLeaderboard = LiveGiftLeaderboard();
  final _ranks = ValueNotifier<List<GiftRank>>(const []);
  lk.EventsListener<lk.RoomEvent>? _roomEvents;
  _ViewerState _state = _ViewerState.joining;
  bool _joining = false;
  bool _sending = false;
  bool _reacting = false;
  bool _following = false;
  bool _choosingGift = false;
  bool _sendingGift = false;
  int _reaction = 0;

  bool get _preview => widget.roomName == null;
  bool get _watching => !_preview && _state == _ViewerState.watching;
  bool get _canGive => (_watching || _preview) && !_sendingGift;

  @override
  void initState() {
    super.initState();
    if (!_preview) unawaited(_join());
  }

  Future<void> _join() async {
    if (_joining) return;
    setState(() {
      _joining = true;
      _state = _ViewerState.joining;
    });
    try {
      final room = await _liveKit.joinBroadcast(widget.roomName!);
      if (!mounted) {
        await _liveKit.disconnect();
        return;
      }

      _roomEvents = room.createListener()
        ..on<lk.TrackSubscribedEvent>((_) => _refresh())
        ..on<lk.TrackUnsubscribedEvent>((_) => _refresh())
        ..on<lk.TrackMutedEvent>((_) => _refresh())
        ..on<lk.TrackUnmutedEvent>((_) => _refresh())
        ..on<lk.ParticipantConnectedEvent>((_) => _refresh())
        ..on<lk.ParticipantDisconnectedEvent>((event) {
          if (event.participant.identity == LiveKitService.hostIdentity) {
            _end();
          } else {
            _refresh();
          }
        })
        ..on<lk.RoomReconnectingEvent>((_) {
          if (mounted) setState(() => _state = _ViewerState.reconnecting);
        })
        ..on<lk.RoomReconnectedEvent>((_) => _syncHost(room))
        ..on<lk.RoomDisconnectedEvent>((_) => _end())
        ..on<lk.DataReceivedEvent>(_receive);
      _syncHost(room);
    } on LiveRoomEndedException {
      if (mounted) setState(() => _state = _ViewerState.ended);
    } catch (error) {
      debugPrint('Live viewer join: $error');
      if (mounted) setState(() => _state = _ViewerState.failed);
    } finally {
      _joining = false;
    }
  }

  void _syncHost(lk.Room room) {
    if (!mounted) return;
    if (!room.remoteParticipants.containsKey(LiveKitService.hostIdentity)) {
      _end();
      return;
    }
    setState(() => _state = _ViewerState.watching);
    unawaited(_requestLeaderboard(room));
  }

  Future<void> _requestLeaderboard(lk.Room room) async {
    try {
      await room.localParticipant?.publishData(
        const [1],
        reliable: true,
        topic: LiveGiftLeaderboard.requestTopic,
        destinationIdentities: const [LiveKitService.hostIdentity],
      );
    } catch (error) {
      debugPrint('Live gift leaderboard request: $error');
    }
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _end() {
    if (!mounted || _state == _ViewerState.ended) return;
    setState(() => _state = _ViewerState.ended);
    unawaited(_leave());
  }

  Future<void> _leave() async {
    try {
      final events = _roomEvents;
      _roomEvents = null;
      await events?.dispose();
      await _liveKit.disconnect();
    } catch (error) {
      debugPrint('Live viewer disconnect: $error');
    }
  }

  void _receive(lk.DataReceivedEvent event) {
    if (!mounted || !_watching) return;
    if (event.topic == LiveKitService.liveReactionTopic) {
      setState(() => _reaction++);
    } else if (event.topic == LiveGift.topic) {
      final gift = LiveGift.fromPayload(event.data);
      if (gift != null)
        _gifts.record(event.participant?.name ?? 'Viewer', gift);
    } else if (event.topic == LiveGiftLeaderboard.topic &&
        (event.participant?.identity ?? event.participantIdentity) ==
            LiveKitService.hostIdentity) {
      final ranks = LiveGiftLeaderboard.readSnapshot(event.data);
      if (ranks != null) _ranks.value = ranks;
    } else if (event.topic == LiveKitService.liveChatTopic &&
        event.data.length <= 1200) {
      final message = utf8.decode(event.data, allowMalformed: true).trim();
      if (message.isNotEmpty) {
        final name = event.participant?.name;
        _append(name == null || name.isEmpty ? 'Viewer' : name, message);
      }
    }
  }

  void _openLeaderboard() {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        backgroundColor: const Color(0xFF251232),
        builder: (_) => GiftLeaderboardSheet(ranks: _ranks),
      ),
    );
  }

  Future<void> _openGifts() async {
    if (!_canGive || _choosingGift) return;
    _choosingGift = true;
    FocusManager.instance.primaryFocus?.unfocus();
    LiveGift? gift;
    try {
      gift = await showModalBottomSheet<LiveGift>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        backgroundColor: const Color(0xFF251232),
        builder: (_) =>
            LiveGiftPicker(hostName: widget.hostName, preview: _preview),
      );
    } finally {
      _choosingGift = false;
    }
    if (gift == null || !mounted) return;
    if (_preview) {
      _gifts.record('You', gift);
      _previewLeaderboard.record('preview-viewer', 'You');
      _ranks.value = _previewLeaderboard.ranked;
      return;
    }

    final participant = _liveKit.room?.localParticipant;
    if (!_watching || participant == null) {
      _notice('The live connection is unavailable.');
      return;
    }

    setState(() => _sendingGift = true);
    try {
      await participant.publishData(
        gift.payload,
        reliable: true,
        topic: LiveGift.topic,
      );
      if (mounted && _watching) _gifts.record('You', gift);
    } catch (error) {
      _notice('Could not send the gift. Try again.');
    } finally {
      if (mounted) setState(() => _sendingGift = false);
    }
  }

  void _append(String sender, String message) {
    setState(() {
      _comments.add((sender: sender, message: message));
      if (_comments.length > 40) _comments.removeAt(0);
    });
  }

  Future<void> _sendMessage() async {
    final text = _message.text.trim();
    final participant = _liveKit.room?.localParticipant;
    if (!_watching || _sending || text.isEmpty || participant == null) return;
    setState(() => _sending = true);
    try {
      await participant.publishData(
        utf8.encode(text),
        reliable: true,
        topic: LiveKitService.liveChatTopic,
      );
      if (mounted) {
        if (_message.text.trim() == text) _message.clear();
        _append(participant.name, text);
      }
    } catch (error) {
      _notice('Could not send the message.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _react() async {
    if (!_watching || _reacting) return;
    setState(() {
      _reacting = true;
      _reaction++;
    });
    try {
      await _liveKit.room?.localParticipant?.publishData(const [
        1,
      ], topic: LiveKitService.liveReactionTopic);
    } catch (error) {
      debugPrint('Live reaction: $error');
    } finally {
      _reacting = false;
    }
  }

  void _notice(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  void dispose() {
    _message.dispose();
    _gifts.dispose();
    _ranks.dispose();
    if (!_joining) unawaited(_leave());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final room = _liveKit.room;
    final host = room?.remoteParticipants[LiveKitService.hostIdentity];
    final camera = host?.getTrackPublicationBySource(lk.TrackSource.camera);
    final track = camera?.track;
    final video =
        _watching && camera?.muted == false && track is lk.RemoteVideoTrack
        ? track
        : null;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF190921),
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (video != null)
              lk.VideoTrackRenderer(
                video,
                key: ObjectKey(video),
                fit: lk.VideoViewFit.cover,
              )
            else
              _cover(),
            const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xB91A091C),
                      Colors.transparent,
                      Color(0xED210E25),
                    ],
                    stops: [0, 0.4, 1],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header(room?.remoteParticipants.length ?? 0),
                  Padding(
                    padding: const EdgeInsets.only(left: 14, right: 14, top: 5),
                    child: Row(
                      children: [
                        Flexible(
                          child: _badge(
                            _preview ? 'Viewer preview' : widget.title,
                            widget.audioOnly
                                ? Icons.graphic_eq
                                : Icons.videocam_outlined,
                          ),
                        ),
                        if ((_preview || _watching) && !keyboardOpen) ...[
                          const Spacer(),
                          const SizedBox(width: 6),
                          _giftCallout(),
                        ],
                      ],
                    ),
                  ),
                  if (_watching || _preview)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 2, 14, 0),
                      child: Row(
                        children: [
                          Flexible(
                            child: ValueListenableBuilder(
                              valueListenable: _ranks,
                              builder: (_, ranks, _) => GiftLeaderboardButton(
                                ranks: ranks,
                                onPressed: _openLeaderboard,
                              ),
                            ),
                          ),
                          if (widget.startedAt case final startedAt?) ...[
                            const SizedBox(width: 8),
                            LiveElapsedTimer(
                              elapsed: () =>
                                  DateTime.now().difference(startedAt),
                            ),
                          ],
                        ],
                      ),
                    ),
                  Expanded(
                    child: _activityArea(
                      status: _status(
                        audioMuted: host?.isMuted ?? true,
                        hasVideo: video != null,
                      ),
                      showGifts: (_preview || _watching) && !keyboardOpen,
                    ),
                  ),
                  _composer(),
                ],
              ),
            ),
            if ((_preview || _watching) && !keyboardOpen)
              LiveGiftEffects(activity: _gifts),
          ],
        ),
      ),
    );
  }

  Widget _activityArea({required Widget? status, required bool showGifts}) {
    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        fit: StackFit.expand,
        children: [
          Center(child: status),
          Align(
            alignment: Alignment.bottomLeft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showGifts) Flexible(child: LiveGiftFeed(activity: _gifts)),
                if (_comments.isNotEmpty)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: constraints.maxHeight * .35,
                    ),
                    child: _chatFeed(),
                  ),
              ],
            ),
          ),
          if (_reaction > 0 && _watching)
            Positioned(
              right: 24,
              bottom: 25,
              child: IgnorePointer(
                child: TweenAnimationBuilder<double>(
                  key: ValueKey(_reaction),
                  tween: Tween(begin: 1, end: 0),
                  duration: const Duration(milliseconds: 900),
                  builder: (_, value, child) => Transform.translate(
                    offset: Offset(0, -30 * (1 - value)),
                    child: Opacity(opacity: value, child: child),
                  ),
                  child: const Icon(Icons.favorite, color: _pink, size: 30),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _chatFeed() {
    return ListView.builder(
      primary: false,
      shrinkWrap: true,
      reverse: true,
      padding: const EdgeInsets.fromLTRB(14, 4, 48, 4),
      itemCount: _comments.length,
      itemBuilder: (_, index) {
        final comment = _comments[_comments.length - index - 1];
        return Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: _badge(
              '${comment.sender}  ${comment.message}',
              Icons.person_outline,
            ),
          ),
        );
      },
    );
  }

  Widget _cover() {
    const placeholder = DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [Color(0xFF6A2691), Color(0xFF190921)],
        ),
      ),
    );
    if (widget.cover.startsWith('assets/')) {
      return Image.asset(
        widget.cover,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
      );
    }
    if (widget.cover.startsWith('http://') ||
        widget.cover.startsWith('https://')) {
      return Image.network(
        widget.cover,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
      );
    }
    return placeholder;
  }

  Widget _header(int viewerCount) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 2),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: () => Navigator.maybePop(context),
            color: Colors.white,
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
          ),
          Expanded(
            child: _badge(widget.hostName, Icons.person_outline, color: _glass),
          ),
          const SizedBox(width: 6),
          if (_watching || _preview) ...[
            _followButton(),
            const SizedBox(width: 6),
          ],
          if (_watching) _badge('$viewerCount', Icons.people_alt_rounded),
          IconButton(
            tooltip: 'Close live',
            onPressed: () => Navigator.maybePop(context),
            color: Colors.white,
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }

  Widget _followButton() {
    const radius = BorderRadius.all(Radius.circular(24));
    return Tooltip(
      message: _following ? 'Unfollow for this live' : 'Follow for this live',
      child: Semantics(
        toggled: _following,
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: BoxDecoration(
              color: _following ? _glass : null,
              gradient: _following
                  ? null
                  : const LinearGradient(colors: [_pink, Color(0xFF9C03DD)]),
              border: Border.all(color: const Color(0x80FF9BDE)),
              borderRadius: radius,
            ),
            child: TextButton(
              onPressed: () => setState(() => _following = !_following),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 34),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: Text(_following ? 'Following' : '+ Follow'),
            ),
          ),
        ),
      ),
    );
  }

  Widget _giftCallout() {
    return OutlinedButton.icon(
      onPressed: _canGive ? _openGifts : null,
      style: OutlinedButton.styleFrom(
        backgroundColor: const Color(0xD7691681),
        foregroundColor: Colors.white,
        side: const BorderSide(color: Color(0xFFDD75FA)),
        minimumSize: const Size(0, 36),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      ),
      icon: Image.asset(
        'assets/images/home/ic_gift.png',
        width: 20,
        height: 20,
        excludeFromSemantics: true,
      ),
      label: const Text('Send Gift'),
    );
  }

  Widget _badge(String text, IconData icon, {Color color = _glass}) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 15),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget? _status({required bool audioMuted, required bool hasVideo}) {
    if (_preview) return null;
    final label = switch (_state) {
      _ViewerState.joining => 'Joining live…',
      _ViewerState.reconnecting => 'Reconnecting…',
      _ViewerState.ended => 'This live has ended',
      _ViewerState.failed => 'Could not join this live',
      _ViewerState.watching when widget.audioOnly =>
        audioMuted ? 'Microphone muted' : 'Audio Live',
      _ViewerState.watching when !hasVideo => 'Waiting for video…',
      _ViewerState.watching => null,
    };
    if (label == null) return null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _badge(label, widget.audioOnly ? Icons.graphic_eq : Icons.sensors),
        if (_state == _ViewerState.failed)
          TextButton(
            onPressed: _join,
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            child: const Text('Try again'),
          ),
        if (_state == _ViewerState.ended)
          TextButton(
            onPressed: () => Navigator.maybePop(context),
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            child: const Text('Back to Home'),
          ),
      ],
    );
  }

  Widget _composer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Open gifts',
            onPressed: _canGive ? _openGifts : null,
            icon: const Icon(Icons.card_giftcard_rounded, color: Colors.white),
            style: IconButton.styleFrom(
              backgroundColor: _pink,
              disabledBackgroundColor: _glass,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              enabled: _watching,
              controller: _message,
              maxLength: 280,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendMessage(),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Type a message…',
                hintStyle: const TextStyle(color: Colors.white70, fontSize: 13),
                counterText: '',
                filled: true,
                fillColor: _glass,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: Colors.white30),
                ),
                suffixIcon: IconButton(
                  tooltip: 'Send message',
                  onPressed: _watching && !_sending ? _sendMessage : null,
                  icon: const Icon(
                    Icons.send_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            tooltip: 'Send heart',
            onPressed: _watching ? _react : null,
            icon: const Icon(Icons.favorite_rounded, color: _pink),
            style: IconButton.styleFrom(backgroundColor: _glass),
          ),
        ],
      ),
    );
  }
}
