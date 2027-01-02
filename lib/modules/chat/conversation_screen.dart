import 'dart:async';

import 'package:flutter/material.dart';
import 'package:system_live/app/widgets/entry_design.dart';
import 'package:system_live/modules/chat/chat_avatar.dart';
import 'package:system_live/modules/chat/chat_samples.dart';
import 'package:system_live/modules/go_live/live_viewer_screen.dart';
import 'package:system_live/services/api_services.dart';
import 'package:system_live/services/chat_api_service.dart';
import 'package:system_live/services/chat_socket_service.dart';

const _incoming = Color(0xFFF0E0FB);
const _secondaryInk = Color(0xFF685A77);

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({
    super.key,
    required this.conversationId,
    required this.name,
    this.imageUrl,
    this.isGroup = false,
    this.sample,
  });

  final int conversationId;
  final String name;
  final String? imageUrl;
  final bool isGroup;
  final ChatSample? sample;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final _draft = TextEditingController();
  final _scroll = ScrollController();
  final _socket = ChatSocketService.instance;
  final _messages = <String, Map<String, dynamic>>{};
  StreamSubscription<Map<String, dynamic>>? _messageSubscription;
  StreamSubscription<String>? _connectionSubscription;
  String? _userId;
  String? _error;
  bool _loading = true;
  bool _refreshing = false;
  bool _sending = false;
  bool _joinedBefore = false;
  int _roomJoinVersion = 0;

  @override
  void initState() {
    super.initState();
    if (widget.sample case final sample?) {
      _userId = ChatSample.viewerId;
      for (final message in sample.history(DateTime.now())) {
        _messages[message['id'].toString()] = message;
      }
      _loading = false;
      return;
    }
    _initialize();
  }

  Future<void> _initialize() async {
    _userId = await ApiService.getCurrentUserId();
    if (!mounted) return;
    _messageSubscription = _socket.messages.listen(_receive);
    _connectionSubscription = _socket.connectionStatus.listen((status) {
      if (status == 'connected') {
        unawaited(_joinRoom());
      } else {
        _roomJoinVersion++;
      }
    });
    unawaited(_connectSocket());
    await _loadMessages();
  }

  Future<void> _connectSocket() async {
    try {
      await _socket.connect();
      if (mounted && _socket.isConnected) await _joinRoom();
    } catch (error) {
      debugPrint('Chat connection: $error');
    }
  }

  Future<void> _joinRoom() async {
    final version = ++_roomJoinVersion;
    try {
      final joined = await _socket.joinConversation(widget.conversationId);
      if (!mounted || !joined || version != _roomJoinVersion) return;
      if (_joinedBefore) await _loadMessages();
      _joinedBefore = true;
    } catch (error) {
      debugPrint('Chat room connection: $error');
    }
  }

  Future<void> _loadMessages() async {
    if (_refreshing || widget.sample != null) return;
    _refreshing = true;
    try {
      final history = await ChatApiService.getMessages(
        conversationId: widget.conversationId,
      );
      if (!mounted) return;
      setState(() {
        for (final message in history) {
          final id = message['id']?.toString();
          if (id != null) _messages[id] = message;
        }
        _loading = false;
        _error = null;
      });
      unawaited(_markRead());
    } catch (error) {
      if (mounted)
        setState(() {
          _loading = false;
          _error = error.toString().replaceFirst('Exception: ', '');
        });
    } finally {
      _refreshing = false;
    }
  }

  Future<void> _markRead() async {
    try {
      await ChatApiService.markAsRead(conversationId: widget.conversationId);
    } catch (error) {
      debugPrint('Could not mark chat as read: $error');
    }
  }

  void _receive(Map<String, dynamic> message) {
    if (!mounted ||
        message['conversation_id'].toString() != '${widget.conversationId}')
      return;
    final id = message['id']?.toString();
    if (id == null || _messages.containsKey(id)) return;

    setState(() => _messages[id] = message);
    if (message['sender_id'].toString() != _userId) unawaited(_markRead());
  }

  Future<void> _send() async {
    final text = _draft.text.trim();
    if (_sending || text.isEmpty) return;
    if (widget.sample != null) {
      final id = _messages.length + 1;
      setState(
        () => _messages['$id'] = {
          'id': id,
          'sender_id': ChatSample.viewerId,
          'message_text': text,
          'created_at': DateTime.now().toIso8601String(),
        },
      );
      _draft.clear();
      if (_scroll.hasClients) _scroll.jumpTo(0);
      return;
    }
    setState(() => _sending = true);
    try {
      final message = await ChatApiService.sendMessage(
        conversationId: widget.conversationId,
        messageText: text,
      );
      if (!mounted) return;
      final id = message['id']?.toString();
      if (id != null) setState(() => _messages[id] = message);
      if (_draft.text.trim() == text) _draft.clear();
      if (_scroll.hasClients) _scroll.jumpTo(0);
    } catch (error) {
      _notice(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _pickEmoji() async {
    final emoji = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          child: Wrap(
            children: [
              for (final value in const [
                '😊',
                '❤️',
                '👍',
                '😍',
                '👋',
                '🎉',
                '🔥',
                '💜',
                '😂',
                '🙌',
              ])
                TextButton(
                  onPressed: () => Navigator.pop(context, value),
                  child: Text(value, style: const TextStyle(fontSize: 24)),
                ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || emoji == null) return;
    final value = _draft.value;
    final start = value.selection.isValid
        ? value.selection.start
        : value.text.length;
    final end = value.selection.isValid
        ? value.selection.end
        : value.text.length;
    final text = value.text.replaceRange(start, end, emoji);
    if (text.length <= 5000) {
      _draft.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: start + emoji.length),
      );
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
    _messageSubscription?.cancel();
    _connectionSubscription?.cancel();
    if (widget.sample == null) {
      _socket.leaveConversation(widget.conversationId);
      _socket.disconnect();
    }
    _draft.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return EntryScaffold(
      showTopWave: false,
      child: Column(
        children: [
          _header(),
          if (widget.sample == ChatSample.pooja) _sampleLiveBanner(),
          Expanded(child: _history()),
          _composer(),
        ],
      ),
    );
  }

  Widget _sampleLiveBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 3, 12, 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8E8FC),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          ChatAvatar(
            name: widget.name,
            assetPath: widget.sample?.avatarAsset,
            size: 36,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.name} is Live Now',
                  style: const TextStyle(
                    color: entryInk,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const Text(
                  'Sample stream',
                  style: TextStyle(color: _secondaryInk, fontSize: 11),
                ),
              ],
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: entryAccent,
              padding: const EdgeInsets.symmetric(horizontal: 9),
              textStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => LiveViewerScreen(
                  roomName: null,
                  hostName: widget.name,
                  title: 'Sample live',
                  cover: widget.sample!.avatarAsset,
                  audioOnly: false,
                ),
              ),
            ),
            child: const Text('Watch Live'),
          ),
        ],
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 5, 3, 7),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back to Chat',
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: entryInk,
              size: 20,
            ),
          ),
          ChatAvatar(
            name: widget.name,
            imageUrl: widget.imageUrl,
            assetPath: widget.sample?.avatarAsset,
            size: 49,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: entryInk,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  widget.sample != null
                      ? 'Sample conversation'
                      : widget.isGroup
                      ? 'Group conversation'
                      : 'Direct message',
                  style: const TextStyle(color: _secondaryInk, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Video call',
            onPressed: () => _notice('Video calls are unavailable.'),
            icon: const Icon(Icons.videocam_outlined, color: entryInk),
          ),
          PopupMenuButton<String>(
            tooltip: 'Conversation options',
            iconColor: entryInk,
            onSelected: (_) => _loadMessages(),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'refresh', child: Text('Refresh messages')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _history() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: entryAccent));
    }
    if (_messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error ?? 'Say hello!',
                style: const TextStyle(color: _secondaryInk),
                textAlign: TextAlign.center,
              ),
              if (_error != null)
                TextButton(
                  onPressed: _loadMessages,
                  child: const Text('Try again'),
                ),
            ],
          ),
        ),
      );
    }

    final items = _messages.values.toList()
      ..sort(
        (a, b) => (int.tryParse(a['id'].toString()) ?? 0).compareTo(
          int.tryParse(b['id'].toString()) ?? 0,
        ),
      );
    final entries = <Widget>[];
    DateTime? previous;
    for (final message in items) {
      final date = DateTime.tryParse(message['created_at'].toString())
          ?.toLocal();
      if (date != null && !DateUtils.isSameDay(date, previous)) {
        final now = DateTime.now();
        final label = DateUtils.isSameDay(date, now)
            ? 'Today'
            : MaterialLocalizations.of(context).formatMediumDate(date);
        entries.add(
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 6, bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 5),
              decoration: BoxDecoration(
                color: _incoming,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                label,
                style: const TextStyle(
                  color: entryInk,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        );
      }
      previous = date ?? previous;
      entries.add(_bubble(message, date));
    }

    return RefreshIndicator(
      color: entryAccent,
      onRefresh: _loadMessages,
      child: ListView(
        controller: _scroll,
        reverse: true,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        children: entries.reversed.toList(),
      ),
    );
  }

  Widget _bubble(Map<String, dynamic> message, DateTime? date) {
    final mine = _userId != null && message['sender_id'].toString() == _userId;
    final time = date == null
        ? ''
        : MaterialLocalizations.of(context)
              .formatTimeOfDay(TimeOfDay.fromDateTime(date));
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        mainAxisAlignment: mine
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!mine) ...[
            ChatAvatar(
              name: message['sender_name']?.toString() ?? widget.name,
              imageUrl: message['sender_image']?.toString() ?? widget.imageUrl,
              assetPath: widget.sample?.avatarAsset,
              size: 36,
            ),
            const SizedBox(width: 7),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: mine ? null : _incoming,
                gradient: mine ? entryGradient : null,
                borderRadius: BorderRadius.circular(19),
              ),
              child: Column(
                crossAxisAlignment: mine
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  Text(
                    message['message_text']?.toString() ?? '',
                    style: TextStyle(
                      color: mine ? Colors.white : entryInk,
                      fontSize: 14,
                      height: 1.3,
                    ),
                  ),
                  if (time.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        time,
                        style: TextStyle(
                          color: mine ? Colors.white : _secondaryInk,
                          fontSize: 10,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SizedBox(width: mine ? 0 : 20),
        ],
      ),
    );
  }

  Widget _composer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
      child: Row(
        children: [
          _accentButton(
            'Send a gift',
            Icons.card_giftcard_rounded,
            () => _notice('Gifts in direct messages are unavailable.'),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: TextField(
              controller: _draft,
              maxLength: 5000,
              maxLines: 3,
              minLines: 1,
              textInputAction: TextInputAction.send,
              textCapitalization: TextCapitalization.sentences,
              onSubmitted: (_) => _send(),
              style: const TextStyle(color: entryInk, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Type a message…',
                counterText: '',
                filled: true,
                fillColor: _incoming,
                isDense: true,
                contentPadding: const EdgeInsets.fromLTRB(11, 9, 2, 9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(26),
                  borderSide: BorderSide.none,
                ),
                suffixIconConstraints: const BoxConstraints(
                  minWidth: 36,
                  minHeight: 40,
                ),
                suffixIcon: IconButton(
                  onPressed: _pickEmoji,
                  tooltip: 'Pick an emoji',
                  icon: const Icon(
                    Icons.sentiment_satisfied_alt_outlined,
                    color: entryInk,
                    size: 21,
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Attach a photo',
            onPressed: () => _notice('Photo messages are unavailable.'),
            icon: const Icon(Icons.image_outlined, color: entryInk),
          ),
          ValueListenableBuilder(
            valueListenable: _draft,
            builder: (_, draft, _) => _accentButton(
              'Send message',
              Icons.send_rounded,
              _sending || draft.text.trim().isEmpty ? null : _send,
            ),
          ),
        ],
      ),
    );
  }

  Widget _accentButton(String label, IconData icon, VoidCallback? action) {
    return Material(
      color: const Color(0xFFDFC2EE),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: action == null ? null : entryGradient,
          shape: BoxShape.circle,
        ),
        child: IconButton(
          tooltip: label,
          onPressed: action,
          color: Colors.white,
          disabledColor: Colors.white,
          icon: Icon(icon, size: 20),
        ),
      ),
    );
  }
}
