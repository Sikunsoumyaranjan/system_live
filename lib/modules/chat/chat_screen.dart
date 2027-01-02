import 'package:flutter/material.dart';
import 'package:system_live/app/widgets/entry_design.dart';
import 'package:system_live/modules/chat/chat_avatar.dart';
import 'package:system_live/modules/chat/chat_samples.dart';
import 'package:system_live/modules/chat/conversation_screen.dart';
import 'package:system_live/modules/profile/notification_settings_screen.dart';
import 'package:system_live/services/api_services.dart';
import 'package:system_live/services/chat_api_service.dart';

const _lightLavender = Color(0xFFF2DDFB);
const _secondaryInk = Color(0xFF665B76);

enum _ChatTab { messages, online, requests }

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, this.onOpenProfile});

  final VoidCallback? onOpenProfile;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _search = TextEditingController();
  late final _sampleRows = ChatSample.values
      .map((sample) => sample.inboxRow(DateTime.now()))
      .toList();
  _ChatTab _tab = _ChatTab.messages;
  var _conversations = <Map<String, dynamic>>[];
  bool _loading = true;
  bool _refreshing = false;
  bool _searching = false;
  bool _openingCreator = false;
  String? _error;

  bool get _showSamples =>
      !_loading && _error == null && _conversations.isEmpty;
  List<Map<String, dynamic>> get _inbox =>
      _showSamples ? _sampleRows : _conversations;

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  Future<void> _loadConversations() async {
    if (_refreshing) return;
    _refreshing = true;
    try {
      final chats = await ChatApiService.getConversations();
      if (mounted)
        setState(() {
          _conversations = chats;
          _error = null;
          _loading = false;
        });
    } catch (error) {
      if (mounted)
        setState(() {
          _error = error.toString().replaceFirst('Exception: ', '');
          _loading = false;
        });
    } finally {
      _refreshing = false;
    }
  }

  String _name(Map<String, dynamic> chat) =>
      (chat['display_name'] ?? chat['title'] ?? 'System Live User').toString();

  String _lastMessage(Map<String, dynamic> chat) {
    final text = chat['last_message']?.toString().trim() ?? '';
    return text.isEmpty ? 'Start a conversation' : text;
  }

  int _id(Map<String, dynamic> chat) =>
      int.tryParse((chat['conversation_id'] ?? chat['id']).toString()) ?? 0;

  Future<void> _openChat(Map<String, dynamic> chat) async {
    final sample = chat['sample'] as ChatSample?;
    final id = _id(chat);
    if (id <= 0 && sample == null) {
      _notice('This conversation is unavailable.');
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ConversationScreen(
          conversationId: id,
          name: _name(chat),
          imageUrl: chat['profile_image']?.toString(),
          isGroup: chat['conversation_type'] == 'group',
          sample: sample,
        ),
      ),
    );
    if (mounted && sample == null) await _loadConversations();
  }

  void _notice(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<List<Map<String, dynamic>>> _availableCreators() async {
    final home = await ApiService.getHome();
    final userId = await ApiService.getCurrentUserId();
    final data = home['data'];
    final creators = data is Map ? data['trendingCreators'] : null;
    if (creators is! List) return [];
    return [
      for (final item in creators.whereType<Map>())
        if ((int.tryParse(item['id'].toString()) ?? 0) > 0 &&
            item['id'].toString() != userId)
          Map<String, dynamic>.from(item),
    ];
  }

  Future<void> _newMessage() async {
    if (_openingCreator) return;
    _openingCreator = true;
    try {
      final creators = _availableCreators();
      final contact = await showModalBottomSheet<Map<String, dynamic>>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (context) => SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Message a creator',
                  style: TextStyle(
                    color: entryInk,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: FutureBuilder(
                    future: creators,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const Center(
                          heightFactor: 3,
                          child: CircularProgressIndicator(color: entryAccent),
                        );
                      }
                      final choices = snapshot.data ?? [];
                      if (choices.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            snapshot.hasError
                                ? 'Could not load creators. Try again.'
                                : 'No creators are available right now.',
                            style: const TextStyle(color: _secondaryInk),
                          ),
                        );
                      }
                      return ListView.builder(
                        shrinkWrap: true,
                        itemCount: choices.length,
                        itemBuilder: (context, index) {
                          final creator = choices[index];
                          final name =
                              (creator['full_name'] ?? 'System Live User')
                                  .toString();
                          return ListTile(
                            leading: ChatAvatar(
                              name: name,
                              imageUrl: creator['profile_image']?.toString(),
                              size: 40,
                            ),
                            title: Text(name),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => Navigator.pop(context, creator),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      if (!mounted || contact == null) return;
      final chat = await ChatApiService.createConversation(
        userId: int.parse(contact['id'].toString()),
      );
      if (!mounted) return;
      await _openChat({
        ...chat,
        'display_name': contact['full_name'],
        'profile_image': contact['profile_image'],
      });
    } catch (error) {
      if (mounted) _notice(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      _openingCreator = false;
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return EntryScaffold(
      showTopWave: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 3, 16, 9),
            child: Text(
              'Chat',
              style: TextStyle(
                color: entryInk,
                fontWeight: FontWeight.w900,
                fontSize: 28,
              ),
            ),
          ),
          _tabs(),
          if (_searching && _tab == _ChatTab.messages)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
              child: TextField(
                controller: _search,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search_rounded),
                  hintText: 'Search conversations',
                  isDense: true,
                ),
              ),
            ),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _header() {
    return SizedBox(
      height: 51,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 90),
            child: EntryBrand(compact: true, logoSize: 32, fontSize: 21),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: IconButton(
                tooltip: 'Open Profile',
                color: entryAccent,
                onPressed: widget.onOpenProfile,
                icon: const Icon(Icons.account_circle_outlined, size: 29),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Notification settings',
                  color: entryInk,
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => const NotificationSettingsScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.notifications_none_rounded),
                ),
                IconButton(
                  tooltip: _searching ? 'Close search' : 'Search conversations',
                  color: entryInk,
                  onPressed: () => setState(() {
                    _searching = !_searching;
                    _tab = _ChatTab.messages;
                    if (!_searching) _search.clear();
                  }),
                  icon: Icon(
                    _searching ? Icons.close_rounded : Icons.search_rounded,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          for (final (tab, label) in const [
            (_ChatTab.messages, 'Messages'),
            (_ChatTab.online, 'Online'),
            (_ChatTab.requests, 'Requests'),
          ])
            Expanded(
              flex: tab == _ChatTab.messages ? 11 : 10,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Material(
                  borderRadius: BorderRadius.circular(25),
                  clipBehavior: Clip.antiAlias,
                  color: _lightLavender,
                  child: Ink(
                    decoration: BoxDecoration(
                      gradient: tab == _tab ? entryGradient : null,
                    ),
                    child: TextButton(
                      onPressed: () {
                        FocusManager.instance.primaryFocus?.unfocus();
                        setState(() => _tab = tab);
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: tab == _tab
                            ? Colors.white
                            : entryAccent,
                        minimumSize: const Size(0, 38),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                      ),
                      child: Text(
                        label,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _body() {
    if (_tab != _ChatTab.messages) {
      return Center(
        child: Text(
          _tab == _ChatTab.online
              ? 'Online status is unavailable.'
              : 'Message requests are unavailable.',
          style: const TextStyle(color: _secondaryInk),
        ),
      );
    }
    final query = _searching ? _search.text.trim().toLowerCase() : '';
    final chats = _inbox.where(
      (chat) =>
          _name(chat).toLowerCase().contains(query) ||
          _lastMessage(chat).toLowerCase().contains(query),
    );
    return RefreshIndicator(
      color: entryAccent,
      onRefresh: _loadConversations,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (_showSamples)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 3, 10, 0),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Sample chats',
                        style: TextStyle(
                          color: _secondaryInk,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _newMessage,
                      child: const Text('New message'),
                    ),
                  ],
                ),
              ),
            ),
          if (!_searching) SliverToBoxAdapter(child: _peopleStrip()),
          if (_loading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: CircularProgressIndicator(color: entryAccent),
              ),
            )
          else if (_error != null || chats.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    if (_error == null && query.isEmpty) ...[
                      const Icon(
                        Icons.chat_bubble_outline_rounded,
                        color: entryAccent,
                        size: 28,
                      ),
                      const SizedBox(height: 9),
                    ],
                    Text(
                      _error ??
                          (query.isEmpty
                              ? 'No conversations yet.'
                              : 'No matching conversations.'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: _secondaryInk),
                    ),
                    if (_error != null)
                      TextButton(
                        onPressed: _loadConversations,
                        child: const Text('Try again'),
                      ),
                    if (_error == null && query.isEmpty)
                      TextButton(
                        onPressed: _newMessage,
                        child: const Text('New message'),
                      ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  for (final chat in chats) _chatRow(chat),
                ]),
              ),
            ),
        ],
      ),
    );
  }

  Widget _peopleStrip() {
    final recent = _inbox
        .where((chat) => chat['conversation_type'] != 'group')
        .take(8);
    return SizedBox(
      height: 103,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        children: [
          Semantics(
            button: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _notice('Story posting is unavailable.'),
              child: Container(
                width: 66,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFDDA8F6)),
                  color: const Color(0xFFFFF3FE),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_circle_rounded,
                      size: 31,
                      color: entryAccent,
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Add Story',
                      style: TextStyle(
                        color: entryInk,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          for (final chat in recent)
            Padding(
              padding: const EdgeInsets.only(left: 5),
              child: InkWell(
                onTap: () => _openChat(chat),
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: 62,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ChatAvatar(
                        name: _name(chat),
                        imageUrl: chat['profile_image']?.toString(),
                        assetPath: (chat['sample'] as ChatSample?)?.avatarAsset,
                        size: 52,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _name(chat),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: entryInk,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _chatRow(Map<String, dynamic> chat) {
    final unread = int.tryParse(chat['unread_count'].toString()) ?? 0;
    return InkWell(
      key: ValueKey('chat-${_id(chat)}'),
      onTap: () => _openChat(chat),
      child: Row(
        children: [
          ChatAvatar(
            name: _name(chat),
            imageUrl: chat['profile_image']?.toString(),
            assetPath: (chat['sample'] as ChatSample?)?.avatarAsset,
            size: 54,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFFEBDFF1))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _name(chat),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: entryInk,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _lastMessage(chat),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _secondaryInk,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _relativeTime(
                          chat['last_message_time'] ?? chat['updated_at'],
                        ),
                        style: const TextStyle(
                          color: _secondaryInk,
                          fontSize: 10,
                        ),
                      ),
                      if (unread > 0)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE90B9F),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            unread > 99 ? '99+' : '$unread',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _relativeTime(Object? raw) {
    final time = DateTime.tryParse(raw?.toString() ?? '')?.toLocal();
    if (time == null) return '';
    final age = DateTime.now().difference(time);
    if (age.inMinutes < 1) return 'Just now';
    if (age.inHours < 1) return '${age.inMinutes} min ago';
    if (age.inDays < 1) return '${age.inHours} h ago';
    if (age.inDays < 7) return '${age.inDays} d ago';
    return MaterialLocalizations.of(context).formatShortDate(time);
  }
}
