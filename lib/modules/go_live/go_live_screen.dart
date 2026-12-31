import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:system_live/modules/go_live/live_comment.dart';
import 'package:system_live/services/livekit_service.dart';
import 'package:system_live/modules/go_live/live_elapsed_timer.dart';
import 'package:system_live/modules/go_live/live_room_activity.dart';
import 'package:system_live/modules/go_live/live_gift_leaderboard.dart';
import 'package:system_live/modules/go_live/live_gifts.dart';

class GoLiveScreen extends StatefulWidget {
  const GoLiveScreen({super.key});

  @override
  State<GoLiveScreen> createState() => _GoLiveScreenState();
}

class _GoLiveScreenState extends State<GoLiveScreen>
    with WidgetsBindingObserver {
  static const _background = Color(0xFF190924);
  static const _pink = Color(0xFFFF09A8);
  static const _gradient = LinearGradient(colors: [_pink, Color(0xFF8000F9)]);
  static const _audioLive = 'Audio Live';
  static const _categories = ['Video Live', _audioLive];

  final _liveKit = LiveKitService();
  final _title = TextEditingController();
  String _category = _categories.first;
  Uint8List? _cover;
  LocalVideoTrack? _preview;
  CameraPosition _position = CameraPosition.front;
  Future<void> _cameraWork = Future<void>.value();
  bool _foreground = true;
  bool _previewFailed = false;
  bool _flipping = false;
  bool _pickingCover = false;
  bool _microphoneEnabled = true;
  bool _changingMic = false;
  bool _broadcastBusy = false;
  bool _isLive = false;
  Stopwatch? _elapsed;
  final _activity = LiveRoomActivity();
  final _leaderboard = LiveGiftLeaderboard();
  Timer? _leaderboardUpdate;
  EventsListener<RoomEvent>? _roomEvents;

  bool get _audioOnly => _category == _audioLive;

  bool get _wantsPreview =>
      mounted && _foreground && !_broadcastBusy && !_isLive && !_audioOnly;

  @override
  void initState() {
    super.initState();
    final binding = WidgetsBinding.instance;
    binding.addObserver(this);
    _foreground =
        binding.lifecycleState == null ||
        binding.lifecycleState == AppLifecycleState.resumed;
    binding.addPostFrameCallback((_) {
      if (mounted && _wantsPreview) unawaited(_refreshPreview());
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // A permission prompt can make the app inactive while it is visible.
    if (state == AppLifecycleState.inactive) return;
    _foreground = state == AppLifecycleState.resumed;
    unawaited(_refreshPreview());
  }

  Future<void> _queueCamera(Future<void> Function() action) {
    return _cameraWork = _cameraWork.then((_) async {
      try {
        await action();
      } catch (error) {
        debugPrint('Go Live camera: $error');
      }
    });
  }

  Future<void> _releasePreview() async {
    final track = _preview;
    if (track == null) return;

    _preview = null;
    if (mounted) setState(() {});
    try {
      await track.stop();
    } finally {
      // Release the camera before waiting on renderer listeners to clean up.
      unawaited(track.dispose());
    }
  }

  Future<void> _refreshPreview() => _queueCamera(() async {
    if (!_wantsPreview) {
      await _releasePreview();
      return;
    }
    if (_preview != null) return;

    setState(() => _previewFailed = false);
    try {
      final track = await LocalVideoTrack.createCameraTrack(
        CameraCaptureOptions(cameraPosition: _position),
      );
      if (!_wantsPreview) {
        await track.dispose();
        return;
      }
      setState(() => _preview = track);
    } catch (error) {
      debugPrint('Go Live preview: $error');
      if (_wantsPreview) setState(() => _previewFailed = true);
    }
  });

  void _message(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  Future<void> _startLive() async {
    if (_broadcastBusy ||
        _isLive ||
        (!_audioOnly && _preview == null) ||
        _flipping) {
      return;
    }
    if (_title.text.trim().isEmpty) {
      _message('Enter a title for your live stream.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _broadcastBusy = true;
      if (_audioOnly) _microphoneEnabled = true;
    });
    try {
      await _refreshPreview();
      if (!mounted || !_foreground) return;

      await _liveKit.startBroadcast(
        title: _title.text.trim(),
        audioOnly: _audioOnly,
        cover: _cover,
        cameraPosition: _position,
        microphoneEnabled: _microphoneEnabled,
      );
      if (!mounted || !_foreground) {
        await _liveKit.disconnect();
        return;
      }

      _roomEvents = _liveKit.room!.createListener()
        ..on<RoomDisconnectedEvent>((_) {
          if (mounted && _isLive && !_broadcastBusy) {
            _message('The live connection ended.');
            unawaited(_endLive());
          }
        })
        ..on<DataReceivedEvent>(_receiveRoomData);
      setState(() {
        _isLive = true;
        _elapsed = Stopwatch()..start();
      });
    } catch (error) {
      debugPrint('Go Live start: $error');
      _message(
        'Could not start the stream. Check your connection and media permissions.',
      );
    } finally {
      if (mounted) {
        setState(() => _broadcastBusy = false);
        unawaited(_refreshPreview());
      }
    }
  }

  void _receiveRoomData(DataReceivedEvent event) {
    if (!mounted || !_isLive || _broadcastBusy) return;
    final identity = event.participant?.identity ?? event.participantIdentity;
    if (!identity.startsWith('viewer-')) return;

    if (event.topic == LiveGiftLeaderboard.requestTopic) {
      if (!_leaderboard.isEmpty) {
        unawaited(_publishLeaderboard(to: identity));
      }
    } else if (event.topic == LiveGift.topic) {
      final gift = LiveGift.fromPayload(event.data);
      if (gift == null) return;

      // The token service gives each guest a public label derived from its ID.
      final shortId = identity
          .substring('viewer-'.length)
          .characters
          .take(4)
          .join();
      final name = event.participant?.name ?? 'Viewer ${shortId.toUpperCase()}';
      _activity.recordGift(name, gift);
      _leaderboard.record(identity, name);
      _leaderboardUpdate ??= Timer(const Duration(milliseconds: 180), () {
        _leaderboardUpdate = null;
        unawaited(_publishLeaderboard());
      });
    } else if (readLiveComment(event) case final comment?) {
      _activity.recordComment(comment);
    }
  }

  Future<void> _publishLeaderboard({String? to}) async {
    if (!_isLive || _broadcastBusy) return;
    try {
      await _liveKit.room?.localParticipant?.publishData(
        _leaderboard.snapshot(),
        reliable: true,
        topic: LiveGiftLeaderboard.topic,
        destinationIdentities: to == null ? null : [to],
      );
    } catch (error) {
      debugPrint('Live gift leaderboard: $error');
    }
  }

  Future<void> _endLive() async {
    setState(() => _broadcastBusy = true);
    _leaderboardUpdate?.cancel();
    _leaderboardUpdate = null;
    _leaderboard.clear();
    _activity.clear();
    try {
      await _roomEvents?.dispose();
      _roomEvents = null;
      await _liveKit.disconnect();
    } catch (error) {
      debugPrint('Go Live disconnect: $error');
      _message('The live connection closed with an error.');
    } finally {
      if (mounted) {
        setState(() {
          _isLive = false;
          _broadcastBusy = false;
          _elapsed?.stop();
          _elapsed = null;
        });
        unawaited(_refreshPreview());
      }
    }
  }

  Future<void> _toggleMicrophone() async {
    final enabled = !_microphoneEnabled;
    if (!_isLive) {
      setState(() => _microphoneEnabled = enabled);
      return;
    }

    setState(() => _changingMic = true);
    try {
      await _liveKit.setMicrophoneEnabled(enabled);
      if (mounted) setState(() => _microphoneEnabled = enabled);
    } catch (error) {
      debugPrint('Go Live microphone: $error');
      _message('Could not change the microphone. Check app permissions.');
    } finally {
      if (mounted) setState(() => _changingMic = false);
    }
  }

  Future<void> _flipCamera() async {
    setState(() => _flipping = true);
    await _queueCamera(() async {
      try {
        if (!mounted || !_foreground) return;
        if (_isLive) {
          _position = await _liveKit.switchCamera();
          return;
        }
        final track = _preview;
        if (track == null) return;
        final next = _position == CameraPosition.front
            ? CameraPosition.back
            : CameraPosition.front;
        await track.setCameraPosition(next);
        _position = next;
      } catch (error) {
        debugPrint('Go Live camera flip: $error');
        _message('Could not switch cameras.');
        if (!_isLive) await _releasePreview();
      }
    });
    if (mounted) {
      setState(() => _flipping = false);
      if (_wantsPreview && _preview == null) unawaited(_refreshPreview());
    }
  }

  Future<void> _chooseCover() async {
    setState(() => _pickingCover = true);
    try {
      final photo = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 480,
        maxHeight: 640,
        imageQuality: 65,
        requestFullMetadata: false,
      );
      if (photo == null) return;
      final bytes = await photo.readAsBytes();
      if (bytes.length > LiveKitService.maxCoverBytes) {
        _message('Choose a smaller cover photo.');
        return;
      }
      if (mounted) setState(() => _cover = bytes);
    } catch (error) {
      debugPrint('Go Live cover: $error');
      _message('Could not open the cover photo.');
    } finally {
      if (mounted) setState(() => _pickingCover = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _foreground = false;
    _title.dispose();
    _elapsed?.stop();
    _leaderboardUpdate?.cancel();
    _activity.dispose();
    unawaited(_roomEvents?.dispose());
    unawaited(
      _queueCamera(() async {
        // During disposal State.mounted is still true until the frame completes.
        final track = _preview;
        _preview = null;
        await track?.dispose();
      }),
    );
    if (_isLive) unawaited(_liveKit.disconnect());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final track = _audioOnly
        ? null
        : (_isLive ? _liveKit.localVideoTrack : _preview);
    final canFlip = track != null && !_broadcastBusy && !_flipping && !kIsWeb;
    final canChangeMic =
        !_broadcastBusy && !_changingMic && (!_audioOnly || _isLive);
    final canLeave = !_isLive && !_broadcastBusy;
    final canPressLive =
        !_broadcastBusy &&
        !_flipping &&
        !_changingMic &&
        (_isLive || _audioOnly || _preview != null);

    return PopScope(
      canPop: canLeave,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _isLive)
          _message('End your live stream before leaving.');
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: _background,
          body: Stack(
            fit: StackFit.expand,
            children: [
              if (track != null)
                VideoTrackRenderer(
                  track,
                  key: ObjectKey(track),
                  fit: VideoViewFit.cover,
                )
              else if (_audioOnly && _cover != null)
                Image.memory(_cover!, fit: BoxFit.cover)
              else
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(-0.55, -0.36),
                      radius: 1,
                      colors: [Color(0xFF692394), _background],
                    ),
                  ),
                ),
              const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xB5000000),
                        Colors.transparent,
                        Colors.transparent,
                        Color(0xE81B0C24),
                      ],
                      stops: [0, 0.24, 0.45, 1],
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: CustomScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Column(
                        children: [
                          _topBar(canLeave, canFlip),
                          if (_elapsed case final elapsed?)
                            LiveElapsedTimer(elapsed: () => elapsed.elapsed),
                          Expanded(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Center(
                                  child: track != null
                                      ? null
                                      : _previewStatus(),
                                ),
                                if (_isLive)
                                  Positioned.fill(
                                    child: LiveRoomFeed(activity: _activity),
                                  ),
                              ],
                            ),
                          ),
                          _detailsPanel(),
                          const SizedBox(height: 19),
                          _tools(canFlip, canChangeMic),
                          const SizedBox(height: 24),
                          _broadcastButton(canPressLive),
                          const SizedBox(height: 38),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (_isLive) LiveGiftEffects(activity: _activity),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar(bool canLeave, bool canFlip) {
    const brandStyle = TextStyle(
      color: Colors.white,
      fontSize: 21,
      fontWeight: FontWeight.w900,
      letterSpacing: -0.5,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: canLeave ? () => Navigator.maybePop(context) : null,
            color: Colors.white,
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
          ),
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/creators/system_live_logo.png',
                      width: 34,
                      height: 34,
                      excludeFromSemantics: true,
                    ),
                    const SizedBox(width: 5),
                    const Text('SYSTEM ', style: brandStyle),
                    ShaderMask(
                      blendMode: BlendMode.srcIn,
                      shaderCallback: _gradient.createShader,
                      child: const Text('LIVE', style: brandStyle),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Switch camera',
            onPressed: canFlip ? _flipCamera : null,
            color: Colors.white,
            icon: const Icon(Icons.cameraswitch_outlined),
          ),
        ],
      ),
    );
  }

  Widget _previewStatus() {
    if (_audioOnly && !_broadcastBusy) {
      if (_cover != null) return const SizedBox.shrink();
      return const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.graphic_eq_rounded, color: Colors.white, size: 42),
          SizedBox(height: 8),
          Text(_audioLive, style: TextStyle(color: Colors.white)),
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!_previewFailed) ...[
            const CircularProgressIndicator(color: Colors.white),
            const SizedBox(height: 12),
            Text(
              _broadcastBusy ? 'Connecting…' : 'Opening camera…',
              style: const TextStyle(color: Colors.white),
            ),
          ] else ...[
            const Icon(
              Icons.videocam_off_outlined,
              color: Colors.white,
              size: 38,
            ),
            const SizedBox(height: 8),
            const Text(
              'Allow camera access in your device settings to preview your video.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white),
            ),
            TextButton(
              onPressed: _refreshPreview,
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: const Text('Retry camera'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _detailsPanel() {
    final editable = !_isLive && !_broadcastBusy;
    const label = TextStyle(color: Colors.white70, fontSize: 13);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xD23A2444),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white30),
      ),
      child: Row(
        children: [
          _coverTile(editable && !_pickingCover),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Live Title', style: label),
                const SizedBox(height: 4),
                TextField(
                  controller: _title,
                  enabled: editable,
                  maxLength: 50,
                  textInputAction: TextInputAction.done,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: _fieldDecoration(
                    hint: 'Enter live title',
                    suffix: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _title,
                      builder: (context, value, child) => Text(
                        '${value.text.characters.length}/50',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                const Text('Category', style: label),
                const SizedBox(height: 4),
                InputDecorator(
                  decoration: _fieldDecoration(),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _category,
                      isExpanded: true,
                      isDense: true,
                      iconEnabledColor: Colors.white,
                      dropdownColor: const Color(0xFF382044),
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      items: [
                        for (final category in _categories)
                          DropdownMenuItem(
                            value: category,
                            child: Row(
                              children: [
                                Icon(
                                  category == _audioLive
                                      ? Icons.graphic_eq_rounded
                                      : Icons.videocam_rounded,
                                  color: _pink,
                                  size: 19,
                                ),
                                const SizedBox(width: 7),
                                Flexible(
                                  child: Text(
                                    category,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                      onChanged: editable
                          ? (value) {
                              setState(() => _category = value!);
                              unawaited(_refreshPreview());
                            }
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _fieldDecoration({String? hint, Widget? suffix}) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Colors.white30),
    );
    return InputDecoration(
      filled: true,
      fillColor: const Color(0x15FFFFFF),
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white60, fontSize: 13),
      suffixIcon: suffix == null ? null : Center(widthFactor: 1, child: suffix),
      suffixIconConstraints: const BoxConstraints(minWidth: 42),
      counterText: '',
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      border: border,
      enabledBorder: border,
      disabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: _pink),
      ),
    );
  }

  Widget _coverTile(bool editable) {
    return Material(
      clipBehavior: Clip.antiAlias,
      color: const Color(0xFF593071),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: const BorderSide(color: Color(0xFFBC78CA)),
      ),
      child: InkWell(
        onTap: editable ? _chooseCover : null,
        child: SizedBox(
          width: 76,
          height: 105,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_cover case final bytes?)
                Image.memory(
                  bytes,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                )
              else
                const Center(
                  child: Icon(Icons.image_outlined, color: Colors.white70),
                ),
              const Align(
                alignment: Alignment.bottomCenter,
                child: ColoredBox(
                  color: Color(0xCC24102A),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 7),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            'Edit Cover',
                            maxLines: 1,
                            style: TextStyle(color: Colors.white, fontSize: 10),
                          ),
                        ),
                        SizedBox(width: 3),
                        Icon(
                          Icons.edit_outlined,
                          color: Colors.white,
                          size: 11,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tools(bool canFlip, bool canChangeMic) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          _tool(Icons.auto_fix_high, 'Beauty'),
          _tool(Icons.filter_vintage_outlined, 'Filter'),
          _tool(Icons.auto_awesome_outlined, 'Effects'),
          _tool(
            Icons.cameraswitch_outlined,
            'Flip',
            onTap: canFlip ? _flipCamera : null,
          ),
          _tool(
            _microphoneEnabled
                ? Icons.mic_none_rounded
                : Icons.mic_off_outlined,
            _microphoneEnabled ? 'Mute' : 'Unmute',
            onTap: canChangeMic ? _toggleMicrophone : null,
            active: !_microphoneEnabled,
          ),
          _tool(Icons.settings_outlined, 'Settings'),
        ],
      ),
    );
  }

  Widget _tool(
    IconData icon,
    String label, {
    VoidCallback? onTap,
    bool active = false,
  }) {
    final color = onTap == null
        ? Colors.white54
        : (active ? _pink : Colors.white);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: color, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _broadcastButton(bool enabled) {
    return FractionallySizedBox(
      widthFactor: .68,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: _gradient,
          borderRadius: BorderRadius.circular(30),
          boxShadow: const [
            BoxShadow(color: Color(0xB3FF09A8), blurRadius: 13),
          ],
        ),
        child: OutlinedButton.icon(
          onPressed: enabled ? (_isLive ? _endLive : _startLive) : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white70,
            side: const BorderSide(color: Colors.white70),
            minimumSize: const Size(0, 50),
          ),
          icon: Icon(_isLive ? Icons.stop_circle_outlined : Icons.sensors),
          label: Text(
            _isLive ? 'End Live' : 'Go Live',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 19),
          ),
        ),
      ),
    );
  }
}
