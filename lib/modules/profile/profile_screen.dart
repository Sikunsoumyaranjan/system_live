import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:system_live/app/routes/app_routes.dart';
import 'package:system_live/app/widgets/entry_design.dart';
import 'package:system_live/modules/chat/chat_avatar.dart';
import 'package:system_live/modules/go_live/go_live_screen.dart';
import 'package:system_live/modules/profile/notification_settings_screen.dart';
import 'package:system_live/modules/profile/profile_creation_screen.dart';
import 'package:system_live/modules/profile/profile_logout.dart';
import 'package:system_live/modules/wallet/wallet_screen.dart';
import 'package:system_live/services/profile_api-service.dart';

const _violet = Color(0xFF7131DC);
const _muted = Color(0xFF655772);
const _panel = Color(0xFFF1E8FC);
const _danger = Color(0xFFD7224F);
const _pillGradient = LinearGradient(
  colors: [Color(0xFFF10AA4), Color(0xFFCB0BAF)],
);

typedef _ProfileLink = ({String label, IconData icon, VoidCallback action});

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.onOpenWallet,
    this.onGoLive,
    this.onOpenNotifications,
  });

  final VoidCallback? onOpenWallet;
  final VoidCallback? onGoLive;
  final VoidCallback? onOpenNotifications;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _profile;
  bool _loading = true;
  bool _loadFailed = false;
  bool _editing = false;
  bool _loggingOut = false;

  String get _name =>
      _profile?['full_name']?.toString().trim().nonEmpty ?? 'System Live User';
  String? get _username => _profile?['username']?.toString().trim().nonEmpty;
  String? get _photo => _profile?['profile_image']?.toString();
  bool get _verified => _profile?['is_verified'] == true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    if (mounted) setState(() => _loading = true);
    try {
      final profile = await ProfileApiService.instance.getMyProfile();
      if (mounted)
        setState(() {
          _profile = profile;
          _loadFailed = false;
          _loading = false;
        });
    } catch (_) {
      if (mounted)
        setState(() {
          _loadFailed = true;
          _loading = false;
        });
    }
  }

  Future<void> _edit({bool photo = false}) async {
    if (_editing || _profile == null) return;
    _editing = true;
    try {
      await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => ProfileCreationScreen(
            initialProfile: _profile,
            pickPhotoOnOpen: photo,
          ),
        ),
      );
      if (mounted) await _loadProfile();
    } finally {
      _editing = false;
    }
  }

  Future<void> _logout() async {
    if (_loggingOut) return;
    _loggingOut = true;
    try {
      await confirmProfileLogout(context);
    } finally {
      _loggingOut = false;
    }
  }

  void _settings() => Get.toNamed(AppRoutes.settings);

  void _notifications() {
    final open = widget.onOpenNotifications;
    if (open != null) {
      open();
    } else {
      Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => const NotificationSettingsScreen()),
      );
    }
  }

  void _wallet() {
    final open = widget.onOpenWallet;
    if (open != null) {
      open();
    } else {
      Navigator.of(context)
          .push<void>(MaterialPageRoute(builder: (_) => const WalletScreen()));
    }
  }

  void _goLive() {
    final open = widget.onGoLive;
    if (open != null) {
      open();
    } else {
      Navigator.of(context)
          .push<void>(MaterialPageRoute(builder: (_) => const GoLiveScreen()));
    }
  }

  void _information(String title, String message) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        top: false,
        child: ListTile(title: Text(title), subtitle: Text(message)),
      ),
    );
  }

  List<_ProfileLink> get _links => [
    (
      label: 'Wallet & Earnings',
      icon: Icons.account_balance_wallet_outlined,
      action: _wallet,
    ),
    (
      label: 'Verification',
      icon: Icons.verified_user_outlined,
      action: () => _information(
        'Verification',
        _verified ? 'Your mobile number is verified.' : 'Verification status will appear here once available for your account.',
      ),
    ),
    (
      label: 'Account & Security',
      icon: Icons.shield_outlined,
      action: _settings,
    ),
    (
      label: 'Notifications',
      icon: Icons.notifications_none_rounded,
      action: _notifications,
    ),
    (
      label: 'Help & Support',
      icon: Icons.help_outline_rounded,
      action: () => _information(
        'Help & Support',
        'In-app support is currently unavailable.',
      ),
    ),
    (
      label: 'About System Live',
      icon: Icons.info_outline_rounded,
      action: () =>
          showAboutDialog(context: context, applicationName: 'System Live'),
    ),
    (label: 'Logout', icon: Icons.logout_rounded, action: _logout),
  ];

  Future<void> _searchActions() async {
    var query = '';
    final links = _links;
    final selected = await showModalBottomSheet<_ProfileLink>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            16,
            0,
            16,
            12 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: StatefulBuilder(
            builder: (context, update) {
              final results = links.where(
                (item) => item.label.toLowerCase().contains(query),
              );
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    onChanged: (text) =>
                        update(() => query = text.trim().toLowerCase()),
                    decoration: const InputDecoration(
                      hintText: 'Search profile actions',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                  if (results.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text('No matching actions.'),
                    ),
                  for (final result in results)
                    ListTile(
                      leading: Icon(result.icon),
                      title: Text(result.label),
                      onTap: () => Navigator.pop(context, result),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
    if (mounted) selected?.action();
  }

  @override
  Widget build(BuildContext context) {
    return EntryScaffold(
      showTopWave: false,
      showBottomWave: false,
      backgroundGradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF9F5FF), Colors.white, Color(0xFFF3EBFF)],
        stops: [0, .53, 1],
      ),
      child: RefreshIndicator(
        color: entryAccent,
        onRefresh: _loadProfile,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(13, 0, 13, 18),
          children: [
            _header(),
            const Padding(
              padding: EdgeInsets.fromLTRB(3, 3, 3, 9),
              child: Text(
                'My Profile',
                style: TextStyle(
                  color: entryInk,
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            _hero(),
            const SizedBox(height: 10),
            _shortcuts(),
            const SizedBox(height: 11),
            _creatorBanner(),
            const SizedBox(height: 10),
            for (final link in _links) _menuTile(link),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return SizedBox(
      height: 47,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 83),
            child: EntryBrand(compact: true, logoSize: 32, fontSize: 21),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              tooltip: 'Settings',
              onPressed: _settings,
              icon: const Icon(Icons.menu_rounded, color: entryInk),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Notifications',
                  onPressed: _notifications,
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    color: entryInk,
                  ),
                ),
                IconButton(
                  tooltip: 'Search profile actions',
                  onPressed: _searchActions,
                  icon: const Icon(Icons.search_rounded, color: entryInk),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _hero() => LayoutBuilder(builder: _buildHero);

  Widget _buildHero(BuildContext context, BoxConstraints constraints) {
    final putEditOnRight =
        constraints.maxWidth >= 330 &&
        MediaQuery.textScalerOf(context).scale(11) <= 14;
    return ClipRRect(
      borderRadius: BorderRadius.circular(19),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
            colors: [Color(0xFF480A92), Color(0xFF690EC6), Color(0xFF7C18E4)],
          ),
        ),
        child: Column(
          children: [
            Stack(
              children: [
                const Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(painter: _ProfileGloss()),
                  ),
                ),
                Positioned(
                  right: 12,
                  top: 1,
                  child: Transform.rotate(
                    angle: .24,
                    child: const _ProfileCrown(size: 41),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 11,
                  ),
                  child: Row(
                    children: [
                      SizedBox.square(
                        dimension: 86,
                        child: Stack(
                          children: [
                            ChatAvatar(name: _name, imageUrl: _photo, size: 82),
                            Positioned(
                              bottom: 3,
                              right: 3,
                              width: 27,
                              height: 27,
                              child: Material(
                                color: entryAccent,
                                shape: const CircleBorder(
                                  side: BorderSide(
                                    color: Colors.white,
                                    width: 1.5,
                                  ),
                                ),
                                child: IconButton(
                                  tooltip: 'Change profile photo',
                                  onPressed: _profile == null
                                      ? null
                                      : () => _edit(photo: true),
                                  icon: const Icon(
                                    Icons.camera_alt_rounded,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                  padding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(child: _identity(showEdit: !putEditOnRight)),
                      if (_profile != null && putEditOnRight)
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 122),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 3, top: 23),
                            child: _editButton(),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            _stats(),
          ],
        ),
      ),
    );
  }

  Widget _identity({required bool showEdit}) {
    final role = _profile?['role'] == 'creator' ? 'Creator' : 'Member';
    if (_loading && _profile == null) {
      return const Align(
        alignment: Alignment.centerLeft,
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    if (_loadFailed && _profile == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Unable to load your profile',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
          ),
          TextButton(
            onPressed: _loadProfile,
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            child: const Text('Try again'),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                _name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                ),
              ),
            ),
            if (_verified) ...[
              const SizedBox(width: 4),
              const Tooltip(
                message: 'Verified mobile number',
                child: Icon(
                  Icons.verified_rounded,
                  size: 17,
                  color: Color(0xFFE4C6FF),
                ),
              ),
            ],
          ],
        ),
        if (_username case final handle?)
          Text(
            handle.startsWith('@') ? handle : '@$handle',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        const SizedBox(height: 3),
        Text(
          role,
          style: const TextStyle(color: Color(0xFFEFE1FF), fontSize: 11),
        ),
        if (showEdit) _editButton(),
      ],
    );
  }

  Widget _editButton() {
    return OutlinedButton(
      onPressed: _edit,
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: Colors.white, width: 1.2),
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 7),
        textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.edit_outlined, size: 13),
          SizedBox(width: 4),
          Flexible(child: Text('Edit Profile', textAlign: TextAlign.center)),
        ],
      ),
    );
  }

  Widget _stats() {
    final stats = [
      ('Live Streams', _profile?['live_stream_count'], '125'),
      ('Followers', _profile?['followers_count'], '48.6K'),
      ('Following', _profile?['following_count'], '126'),
      ('Likes', _profile?['likes_count'], '2.4M'),
    ];
    final hasSampleStats = stats.any((stat) => stat.$2 == null);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFF8F2FF),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Column(
          children: [
            Row(
              children: [
                for (final (index, (label, value, sample))
                    in stats.indexed) ...[
                  if (index > 0)
                    Container(
                      width: 1,
                      height: 25,
                      color: const Color(0xFFDEC9F4),
                    ),
                  Expanded(
                    child: Column(
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            value?.toString() ?? sample,
                            style: const TextStyle(
                              color: entryInk,
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: entryInk, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            if (hasSampleStats)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  'Sample stats',
                  style: TextStyle(color: _muted, fontSize: 9),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _shortcuts() {
    const shortcuts = [
      ('My Live', Icons.play_circle_filled_rounded, _violet),
      ('My Videos', Icons.videocam_rounded, _violet),
      ('My Gallery', Icons.photo_rounded, _violet),
      ('My Gifts', Icons.card_giftcard_rounded, _violet),
      ('My Favorites', Icons.star_rounded, Color(0xFFFFAB1A)),
    ];
    return Row(
      children: [
        for (final (index, (label, icon, color)) in shortcuts.indexed) ...[
          if (index != 0) const SizedBox(width: 5),
          Expanded(
            child: Material(
              color: _panel,
              surfaceTintColor: Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _information(
                  label,
                  'This activity will appear once it is available for your account.',
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(2, 8, 2, 7),
                  child: Column(
                    children: [
                      Icon(icon, color: color, size: 24),
                      const SizedBox(height: 4),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 9,
                          color: entryInk,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _creatorBanner() {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(17),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8318E1), Color(0xFF5C10B6), Color(0xFF430B86)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 5),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      _ProfileCrown(gold: true, size: 28),
                      SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Become a Creator',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Text(
                    'Go Live, Get Gifts & Earn Real Money!',
                    style: TextStyle(color: Colors.white, fontSize: 11),
                  ),
                  const SizedBox(height: 3),
                  DecoratedBox(
                    decoration: const ShapeDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFEB0DB1), Color(0xFFAB1DED)],
                      ),
                      shape: StadiumBorder(
                        side: BorderSide(color: Colors.white, width: 1.3),
                      ),
                    ),
                    child: TextButton(
                      onPressed: _goLive,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 26),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 4,
                        ),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        textStyle: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(child: Text('Go Live Now')),
                          Icon(Icons.play_arrow_rounded, size: 15),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const _CreatorIllustration(),
          ],
        ),
      ),
    );
  }

  Widget _menuTile(_ProfileLink link) {
    final color = link.label == 'Logout' ? _danger : entryInk;
    final pill = switch (link.label) {
      'Wallet & Earnings' => '₹28,500',
      'Verification' => _verified ? 'Verified' : 'Get Verified',
      _ => null,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: const Color(0xFFFBF8FF),
        shape: StadiumBorder(side: BorderSide(color: _panel)),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          dense: true,
          visualDensity: const VisualDensity(vertical: -3),
          minLeadingWidth: 22,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          onTap: link.action,
          leading: Icon(link.icon, color: color, size: 21),
          title: Text(
            link.label,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (pill != null)
                DecoratedBox(
                  decoration: const ShapeDecoration(
                    gradient: _pillGradient,
                    shape: StadiumBorder(),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: pill),
                          if (link.label == 'Wallet & Earnings')
                            const TextSpan(
                              text: ' · Sample',
                              style: TextStyle(fontSize: 8),
                            ),
                        ],
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              const Icon(
                Icons.chevron_right_rounded,
                color: entryInk,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension on String {
  String? get nonEmpty => isEmpty ? null : this;
}

class _CreatorIllustration extends StatelessWidget {
  const _CreatorIllustration();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 88,
      height: 67,
      child: CustomPaint(painter: _CreatorIllustrationPainter()),
    );
  }
}

class _CreatorIllustrationPainter extends CustomPainter {
  const _CreatorIllustrationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 88, size.height / 67);
    const glowBounds = Rect.fromLTWH(5, 0, 76, 67);
    canvas.drawOval(
      glowBounds,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xA5FC3EFF), Color(0x00FC3EFF)],
        ).createShader(glowBounds),
    );
    final tile = Path()
      ..moveTo(22, 24)
      ..quadraticBezierTo(22, 13, 32, 17)
      ..lineTo(63, 29)
      ..quadraticBezierTo(74, 34, 65, 41)
      ..lineTo(34, 58)
      ..quadraticBezierTo(23, 63, 22, 51)
      ..close();
    canvas.drawPath(
      tile,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFED2ED6), Color(0xFF7307D7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(tile.getBounds()),
    );
    canvas.drawPath(
      tile,
      Paint()
        ..color = const Color(0xFFF5A4FF)
        ..strokeWidth = 1.8
        ..style = PaintingStyle.stroke,
    );
    final play = Path()
      ..moveTo(37, 29)
      ..quadraticBezierTo(37, 27, 40, 29)
      ..lineTo(51, 35)
      ..quadraticBezierTo(54, 37, 51, 39)
      ..lineTo(40, 46)
      ..quadraticBezierTo(37, 47, 37, 44)
      ..close();
    canvas.drawPath(play, Paint()..color = Colors.white);
    final signal = Paint()
      ..color = const Color(0xFFFFAF79)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final radius in [11.0, 17.0]) {
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(63, 22), radius: radius),
        -1.53,
        1.42,
        false,
        signal,
      );
    }
    _coin(canvas, const Offset(14, 57), 23);
    _coin(canvas, const Offset(73, 57), 23);
    canvas.restore();
  }

  void _coin(Canvas canvas, Offset center, double width) {
    final face = Rect.fromCenter(center: center, width: width, height: 9);
    final side = RRect.fromRectAndRadius(
      face.inflate(.4).shift(const Offset(0, 2.5)),
      const Radius.circular(5),
    );
    canvas.drawRRect(
      side,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFB91C), Color(0xFFD76402), Color(0xFFFBA41D)],
        ).createShader(side.outerRect),
    );
    canvas.drawOval(
      face,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF2AA), Color(0xFFFFAA18)],
        ).createShader(face),
    );
    canvas.drawOval(
      face.deflate(2),
      Paint()
        ..color = const Color(0xFFE88C0D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .7,
    );
  }

  @override
  bool shouldRepaint(_CreatorIllustrationPainter oldDelegate) => false;
}

class _ProfileCrown extends StatelessWidget {
  const _ProfileCrown({required this.size, this.gold = false});

  final double size;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _ProfileCrownPainter(gold)),
    );
  }
}

class _ProfileCrownPainter extends CustomPainter {
  const _ProfileCrownPainter(this.gold);

  final bool gold;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final outline = Path()
      ..moveTo(2.5, 8)
      ..quadraticBezierTo(9, 15, 12, 4)
      ..quadraticBezierTo(15, 15, 21.5, 8)
      ..lineTo(19, 19)
      ..quadraticBezierTo(12, 21, 5, 19)
      ..close();
    final color = gold ? const Color(0xFFFFC735) : const Color(0xB2DB91FF);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.35
      ..strokeJoin = StrokeJoin.round;
    if (gold) {
      canvas.drawPath(
        outline,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFEE83), Color(0xFFFFC324), Color(0xFFF08507)],
          ).createShader(outline.getBounds()),
      );
    }
    canvas.drawPath(outline, paint);
    paint.style = PaintingStyle.fill;
    canvas.drawCircle(const Offset(2.5, 7.4), 1.7, paint);
    canvas.drawCircle(const Offset(12, 4), 1.8, paint);
    canvas.drawCircle(const Offset(21.5, 7.4), 1.7, paint);
    if (gold) {
      canvas.drawLine(
        const Offset(6, 17.5),
        const Offset(18, 17.5),
        Paint()
          ..color = const Color(0xFFFFE37D)
          ..strokeWidth = 1,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ProfileCrownPainter oldDelegate) =>
      oldDelegate.gold != gold;
}

class _ProfileGloss extends CustomPainter {
  const _ProfileGloss();

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final path = Path()
      ..moveTo(size.width * .27, size.height)
      ..quadraticBezierTo(
        size.width * .66,
        size.height * .9,
        size.width * .83,
        0,
      )
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [Color(0x00FFFFFF), Color(0x5CB689FF), Color(0x0AFFFFFF)],
        ).createShader(bounds),
    );
  }

  @override
  bool shouldRepaint(_ProfileGloss oldDelegate) => false;
}
