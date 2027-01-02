import 'package:flutter/material.dart';
import 'package:system_live/app/widgets/entry_design.dart';
import 'package:system_live/modules/chat/chat_avatar.dart';
import 'package:system_live/modules/chat/chat_samples.dart';
import 'package:system_live/modules/chat/conversation_screen.dart';
import 'package:system_live/modules/go_live/live_viewer_screen.dart';

const _muted = Color(0xFF635970);
const _lavender = Color(0xFFF2DFF9);
const _pink = Color(0xFFF0129F);
const _poojaPortrait = 'assets/creators/creator_08.jpg';
const _riyaPortrait = 'assets/creators/creator_02.jpg';
const _nehaPortrait = 'assets/creators/creator_07.jpg';

enum _Filter { all, live, gifts, follows, system }

enum _Notice {
  stream(
    _Filter.live,
    'Pooja',
    ' is Live Now',
    'Join her live stream and chat now!',
    '2 min ago',
  ),
  follow(_Filter.follows, 'Riya', ' started following you', '', '5 min ago'),
  gift(
    _Filter.gifts,
    'Aman Singh',
    ' sent you a Gift',
    'Sent Crown 👑 ×5',
    '10 min ago',
  ),
  like(_Filter.live, 'Neha', ' liked your Live', '', '25 min ago'),
  message(
    null,
    'Sakshi',
    ' sent you a message',
    'Thank you so much ❤️',
    '40 min ago',
  ),
  update(
    _Filter.system,
    'System Update',
    '',
    'New features are now available!',
    '2 hours ago',
  );

  const _Notice(
    this.filter,
    this.name,
    this.action,
    this.description,
    this.time,
  );

  final _Filter? filter;
  final String name;
  final String action;
  final String description;
  final String time;
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  static Future<void> open(BuildContext context) => Navigator.of(
    context,
  ).push<void>(MaterialPageRoute(builder: (_) => const NotificationsScreen()));

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  var _filter = _Filter.all;
  bool _cleared = false;
  bool _following = false;

  @override
  Widget build(BuildContext context) {
    final items = _cleared
        ? const <_Notice>[]
        : _Notice.values
              .where((item) => _filter == _Filter.all || item.filter == _filter)
              .toList();
    return EntryScaffold(
      showTopWave: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Back',
                  color: entryInk,
                  onPressed: widget.onBack ?? () => Navigator.maybePop(context),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 21),
                ),
                const Expanded(
                  child: Center(
                    child: EntryBrand(
                      compact: true,
                      logoSize: 34,
                      fontSize: 22,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Clear notifications',
                  onPressed: _cleared ? null : _confirmClear,
                  color: entryInk,
                  icon: const Icon(Icons.delete_outline_rounded, size: 24),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 8, 14, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Notifications',
                    style: TextStyle(
                      color: entryInk,
                      fontSize: 27,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Text(
                  'Preview',
                  style: TextStyle(
                    color: entryAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          _filters(),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                      _cleared
                          ? 'No notifications'
                          : 'No notifications in this category',
                      style: const TextStyle(color: _muted),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const Divider(
                      indent: 69,
                      height: 1,
                      thickness: 1,
                      color: Color(0xFFEEE0F3),
                    ),
                    itemBuilder: (context, index) => _row(items[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filters() {
    const options = [
      (_Filter.all, 'All'),
      (_Filter.live, 'Live'),
      (_Filter.gifts, 'Gifts'),
      (_Filter.follows, 'Follows'),
      (_Filter.system, 'System'),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          for (final (index, (filter, label)) in options.indexed) ...[
            if (index != 0) const SizedBox(width: 6),
            Expanded(
              child: Semantics(
                selected: filter == _filter,
                child: Material(
                  color: _lavender,
                  borderRadius: BorderRadius.circular(24),
                  clipBehavior: Clip.antiAlias,
                  child: Ink(
                    decoration: BoxDecoration(
                      gradient: filter == _filter ? entryGradient : null,
                    ),
                    child: TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: filter == _filter
                            ? Colors.white
                            : entryAccent,
                        minimumSize: const Size(0, 37),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 7,
                        ),
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      onPressed: () => setState(() => _filter = filter),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(label, maxLines: 1),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(_Notice item) {
    final action = switch (item) {
      _Notice.stream || _Notice.like => () => _openLive(item),
      _Notice.message => _openMessage,
      _Notice.update || _Notice.gift => () => _openDetail(item),
      _Notice.follow => null,
    };
    return InkWell(
      onTap: action,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            _leading(item),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: item.name,
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                        TextSpan(text: item.action),
                      ],
                    ),
                    style: const TextStyle(
                      color: entryInk,
                      fontSize: 15.5,
                      height: 1.18,
                    ),
                  ),
                  if (item.description.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        item.description,
                        style: const TextStyle(color: entryInk, fontSize: 13),
                      ),
                    ),
                  const SizedBox(height: 3),
                  Text(
                    item.time,
                    style: const TextStyle(color: _muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            _trailing(item),
          ],
        ),
      ),
    );
  }

  Widget _leading(_Notice item) {
    if (item == _Notice.stream || item == _Notice.follow) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          ChatAvatar(
            name: item.name,
            assetPath: item == _Notice.stream ? _poojaPortrait : _riyaPortrait,
            size: 59,
          ),
          if (item == _Notice.stream)
            const Positioned(bottom: -2, right: 0, child: _LiveBadge())
          else
            Positioned(
              bottom: 0,
              right: 0,
              child: CircleAvatar(
                radius: 9,
                backgroundColor: entryAccent,
                child: const Icon(
                  Icons.person_add_alt_rounded,
                  size: 11,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      );
    }

    final (icon, color, background) = switch (item) {
      _Notice.gift => (
        Icons.card_giftcard_rounded,
        const Color(0xFFE54A2C),
        _lavender,
      ),
      _Notice.like => (Icons.favorite_rounded, _pink, const Color(0xFFFFE1F3)),
      _Notice.message => (
        Icons.chat_bubble_outline_rounded,
        entryAccent,
        _lavender,
      ),
      _ => (
        Icons.campaign_rounded,
        const Color(0xFFF4A117),
        const Color(0xFFFFEBC9),
      ),
    };
    return CircleAvatar(
      radius: 29.5,
      backgroundColor: background,
      child: Icon(icon, color: color, size: 28),
    );
  }

  Widget _trailing(_Notice item) {
    return switch (item) {
      _Notice.stream || _Notice.like => _thumbnail(item),
      _Notice.follow => OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: _following ? entryAccent : Colors.white,
          backgroundColor: _following ? _lavender : entryAccent,
          side: BorderSide.none,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
        ),
        onPressed: () => setState(() => _following = !_following),
        child: Text(_following ? 'Following' : 'Follow Back'),
      ),
      _Notice.gift => const Padding(
        padding: EdgeInsets.only(right: 4),
        child: Text('👑', style: TextStyle(fontSize: 32)),
      ),
      _Notice.message => const CircleAvatar(
        backgroundColor: _pink,
        radius: 13,
        child: Text(
          '2',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      _Notice.update => const Icon(
        Icons.chevron_right_rounded,
        color: entryInk,
      ),
    };
  }

  Widget _thumbnail(_Notice item) {
    final portrait = item == _Notice.stream ? _poojaPortrait : _nehaPortrait;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 73,
        height: 59,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(portrait, fit: BoxFit.cover),
            const Center(
              child: Icon(
                Icons.play_circle_outline_rounded,
                color: Colors.white,
                size: 26,
                shadows: [Shadow(color: Colors.black87, blurRadius: 7)],
              ),
            ),
            if (item == _Notice.stream)
              const Positioned(top: 3, right: 3, child: _LiveBadge()),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear notifications?'),
        content: const Text('This clears the sample inbox for this session.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) setState(() => _cleared = true);
  }

  void _openLive(_Notice item) {
    final creator = item == _Notice.stream ? ChatSample.pooja : ChatSample.neha;
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => LiveViewerScreen(
          roomName: null,
          hostName: creator.displayName,
          title: 'Sample live',
          cover: item == _Notice.stream ? _poojaPortrait : _nehaPortrait,
          audioOnly: false,
        ),
      ),
    );
  }

  void _openMessage() {
    const sample = ChatSample.sakshi;
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ConversationScreen(
          conversationId: 0,
          name: sample.displayName,
          sample: sample,
        ),
      ),
    );
  }

  void _openDetail(_Notice item) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        top: false,
        child: ListTile(
          title: Text('${item.name}${item.action}'),
          subtitle: Text('${item.description}\nSample notification'),
        ),
      ),
    );
  }
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _pink,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Text(
          '• LIVE',
          style: TextStyle(
            color: Colors.white,
            fontSize: 7,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}
