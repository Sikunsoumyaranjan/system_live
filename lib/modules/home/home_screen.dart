import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:system_live/modules/wallet/wallet_screen.dart';
import 'package:system_live/services/api_services.dart';
import 'package:system_live/utils/responsive.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onOpenProfile});

  final VoidCallback onOpenProfile;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _background = Color(0xFF070617);
  static const _surface = Color(0xFF18152E);
  static const _purple = Color(0xFFAA3DFA);
  static const _pink = Color(0xFFFF60DF);
  static const _muted = Color(0xFFBFB6D5);
  static const _live = Color(0xFFF51D52);
  static const _gutter = 18.0;

  static const _filters = [
    (label: 'For You', icon: Icons.home_rounded, color: _pink),
    (label: 'Live', icon: Icons.podcasts_rounded, color: Color(0xFFC66AFF)),
    (label: 'Following', icon: Icons.favorite_border_rounded, color: _pink),
    (
      label: 'Trending',
      icon: Icons.local_fire_department_rounded,
      color: Color(0xFFFFA34A),
    ),
    (label: 'New', icon: Icons.auto_awesome_rounded, color: _pink),
    (
      label: 'Events',
      icon: Icons.event_available_rounded,
      color: Color(0xFFCE6AFF),
    ),
  ];

  static const _sampleCategories = [
    {'name': 'Music', 'icon': 'music'},
    {'name': 'Chat', 'icon': 'chat'},
    {'name': 'Dance', 'icon': 'dance'},
    {'name': 'Gaming', 'icon': 'gaming'},
    {'name': 'Talent', 'icon': 'talent'},
  ];

  static const _categoryColors = [
    Color(0xFFC34EFF),
    Color(0xFF63C7FF),
    Color(0xFFFF65CF),
    Color(0xFF58A6FF),
    Color(0xFFFFBF53),
  ];

  static const _sampleCreators = [
    {
      'name': 'Riya_07',
      'image': 'assets/creators/creator_04.jpg',
      'viewers': 12400,
      'is_live': true,
    },
    {
      'name': 'NehaLive',
      'image': 'assets/creators/creator_07.jpg',
      'viewers': 8900,
    },
    {
      'name': 'Pooja_24',
      'image': 'assets/creators/creator_02.jpg',
      'viewers': 6700,
    },
    {
      'name': 'Sara_Official',
      'image': 'assets/creators/creator_06.jpg',
      'viewers': 5100,
    },
    {
      'name': 'Kirti_Live',
      'image': 'assets/creators/creator_09.jpg',
      'viewers': 4300,
    },
  ];

  static const _sampleFeature = {
    'host_name': 'Ananya_Live',
    'title': 'Music • Chat • Q&A',
    'image': 'assets/creators/banner_creator.jpg',
    'host_image': 'assets/creators/creator_07.jpg',
    'viewers': 8600,
    'host_verified': true,
  };

  static const _sampleBanners = [
    {'image': 'assets/creators/banner_01.png'},
    {'image': 'assets/creators/banner_02.png'},
  ];

  static const _sampleRooms = [
    {
      'name': 'Pooja_24',
      'title': 'Bollywood music night',
      'image': 'assets/creators/creator_02.jpg',
      'viewers': 4200,
      'category': 'Music',
    },
    {
      'name': 'Riya_07',
      'title': 'Let’s chat',
      'image': 'assets/creators/creator_04.jpg',
      'viewers': 3700,
      'category': 'Chat',
    },
    {
      'name': 'NehaLive',
      'title': 'Dance with me',
      'image': 'assets/creators/creator_07.jpg',
      'viewers': 3200,
      'category': 'Dance',
    },
    {
      'name': 'Kirti_Live',
      'title': 'Gaming and fun',
      'image': 'assets/creators/creator_09.jpg',
      'viewers': 950,
      'category': 'Gaming',
    },
  ];

  final _searchController = TextEditingController();
  final _bannerController = PageController();
  Timer? _bannerTimer;
  var _bannerIndex = 0;
  var _filter = 0;
  var _query = '';
  String? _category;
  var _loading = false;
  var _showingPreview = true;
  var _loadFailed = false;
  var _draggingBanner = false;

  List<Map<String, dynamic>> _banners = _sampleBanners;
  List<Map<String, dynamic>> _categories = _sampleCategories;
  List<Map<String, dynamic>> _creators = _sampleCreators;
  List<Map<String, dynamic>> _rooms = _sampleRooms;

  Map<String, dynamic>? get _featuredRoom =>
      _showingPreview ? _sampleFeature : _rooms.firstOrNull;

  int get _bannerCount => _banners.length + (_featuredRoom == null ? 0 : 1);

  @override
  void initState() {
    super.initState();
    _loadHomeData();
    _bannerTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      if (!_bannerController.hasClients ||
          _draggingBanner ||
          _bannerCount < 2) {
        return;
      }
      _bannerController.animateToPage(
        (_bannerIndex + 1) % _bannerCount,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadHomeData() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final response = await ApiService.getHome();
      final data = response['data'];
      if (data is! Map) throw const FormatException('Invalid Home response');
      if (!mounted) return;

      final categories = _items(data['categories']);
      if (_bannerController.hasClients) _bannerController.jumpToPage(0);
      setState(() {
        _banners = _items(data['banners'])
            .where((banner) => _imageSource(banner).isNotEmpty)
            .toList();
        _categories = categories.isEmpty ? _sampleCategories : categories;
        if (!_categories.any((item) => item['name'] == _category)) {
          _category = null;
        }
        _creators = _items(data['trendingCreators']);
        _rooms = _items(data['liveRooms']);
        _bannerIndex = 0;
        _showingPreview = false;
        _loadFailed = false;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadFailed = true;
        _loading = false;
      });
    }
  }

  List<Map<String, dynamic>> _items(dynamic value) => value is List
      ? value.whereType<Map>().map(Map<String, dynamic>.from).toList()
      : [];

  String _text(dynamic value, [String fallback = '']) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? fallback : text;
  }

  String _imageSource(Map<String, dynamic> item) => _text(
    item['image_url'] ??
        item['thumbnail_url'] ??
        item['profile_image'] ??
        item['image'] ??
        item['host_image'],
  );

  String _roomHost(Map<String, dynamic> room) =>
      _text(room['host_name'] ?? room['name'], 'Creator');

  int _viewerCount(Map<String, dynamic> item) =>
      int.tryParse(_text(item['viewer_count'] ?? item['viewers'])) ?? 0;

  String _compactCount(int count) {
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return '$count';
  }

  bool _matchesQuery(Iterable<dynamic> fields) =>
      _query.isEmpty ||
      fields.any((value) => _text(value).toLowerCase().contains(_query));

  List<Map<String, dynamic>> get _visibleRooms {
    final rooms = _rooms.where((room) {
      final category = _text(room['category']);
      if (_category != null &&
          category.isNotEmpty &&
          category.toLowerCase() != _category!.toLowerCase()) {
        return false;
      }
      if (_filter == 2 && room['is_following'] != true) return false;
      if (_filter == 5 && room['is_event'] != true) return false;
      return _matchesQuery([_roomHost(room), room['title'], category]);
    }).toList();

    if (_filter == 3) {
      rooms.sort((a, b) => _viewerCount(b).compareTo(_viewerCount(a)));
    }
    if (_filter == 4) {
      rooms.sort(
        (a, b) => (int.tryParse(_text(b['id'])) ?? 0).compareTo(
          int.tryParse(_text(a['id'])) ?? 0,
        ),
      );
    }
    return rooms;
  }

  Widget _image(String source, {BoxFit fit = BoxFit.cover}) {
    Widget fallback() => const ColoredBox(
      color: _surface,
      child: Center(child: Icon(Icons.person_rounded, color: _muted)),
    );

    if (source.startsWith('http://') || source.startsWith('https://')) {
      return Image.network(
        source,
        fit: fit,
        errorBuilder: (_, _, _) => fallback(),
      );
    }
    if (source.startsWith('assets/')) {
      return Image.asset(
        source,
        fit: fit,
        errorBuilder: (_, _, _) => fallback(),
      );
    }
    return fallback();
  }

  @override
  Widget build(BuildContext context) {
    final rooms = _visibleRooms;
    final creators = _creators
        .where(
          (creator) => _matchesQuery([creator['full_name'], creator['name']]),
        )
        .toList();
    final categories = _categories
        .where((category) => _matchesQuery([category['name']]))
        .toList();

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: RefreshIndicator(
              onRefresh: _loadHomeData,
              color: _pink,
              backgroundColor: _surface,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(_gutter, 4, _gutter, 18),
                children: [
                  _header(),
                  const SizedBox(height: 8),
                  _searchBar(),
                  const SizedBox(height: 9),
                  _filterRow(),
                  const SizedBox(height: 10),
                  if (_query.isEmpty && _bannerCount > 0) _hero(),
                  if (creators.isNotEmpty) _creatorSection(creators),
                  if (categories.isNotEmpty) _categorySection(categories),
                  _roomSection(rooms),
                  if (_loadFailed)
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _showingPreview
                                ? 'Showing preview content. Live data is unavailable.'
                                : 'Couldn’t refresh live data.',
                            style: const TextStyle(color: _muted, fontSize: 11),
                          ),
                        ),
                        TextButton(
                          onPressed: _loadHomeData,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Image.asset(
                'assets/creators/system_live_logo.png',
                width: 36,
                height: 38,
              ),
              const SizedBox(width: 5),
              const Flexible(
                child: Text(
                  'SYSTEM\nLIVE',
                  maxLines: 2,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
        Tooltip(
          message: 'Open Wallet',
          child: Material(
            color: const Color(0xFF181029),
            shape: const StadiumBorder(
              side: BorderSide(color: Color(0xFF533574)),
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => _openWallet(),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(7, 4, 5, 4),
                child: Row(
                  children: const [
                    Icon(
                      Icons.monetization_on_rounded,
                      size: 20,
                      color: Color(0xFFFFC452),
                    ),
                    SizedBox(width: 4),
                    Text(
                      WalletScreen.previewBalance,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: 5),
                    Icon(Icons.add_circle_rounded, size: 19, color: _purple),
                  ],
                ),
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Notifications',
          onPressed: () => _showList('Notifications', const [
            ListTile(title: Text('No notifications yet')),
          ]),
          icon: const Icon(Icons.notifications_none_rounded),
          color: Colors.white,
        ),
        IconButton(
          tooltip: 'Open Profile',
          onPressed: widget.onOpenProfile,
          style: IconButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(36, 42),
          ),
          icon: CircleAvatar(
            radius: 14,
            backgroundColor: _surface,
            child: const Icon(Icons.person_rounded, color: _muted, size: 18),
          ),
        ),
      ],
    );
  }

  void _openWallet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: _background,
      builder: (context) =>
          const FractionallySizedBox(heightFactor: .9, child: WalletScreen()),
    );
  }

  Widget _searchBar() {
    return TextField(
      controller: _searchController,
      onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
      textInputAction: TextInputAction.search,
      style: const TextStyle(color: Colors.white, fontSize: 13),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: const Color(0xFF242039),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 10,
          horizontal: 12,
        ),
        prefixIcon: const Icon(Icons.search_rounded, size: 19, color: _muted),
        prefixIconConstraints: const BoxConstraints(minWidth: 38),
        suffixIcon: _query.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
                icon: const Icon(Icons.close_rounded, size: 17),
              ),
        suffixIconConstraints: const BoxConstraints(
          minWidth: 36,
          minHeight: 36,
        ),
        hintText: 'Search creators, live streams, or categories',
        hintStyle: const TextStyle(color: _muted, fontSize: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: Color(0xFF4A366A)),
        ),
      ),
    );
  }

  Widget _filterRow() {
    return _tileRow(
      count: _filters.length,
      height: 50,
      itemBuilder: (index) {
        final filter = _filters[index];
        return _shortcut(
          label: filter.label,
          icon: filter.icon,
          color: filter.color,
          selected: _filter == index,
          onTap: () => setState(() {
            _filter = index;
            _category = null;
          }),
        );
      },
    );
  }

  Widget _tileRow({
    required int count,
    required double height,
    required Widget Function(int) itemBuilder,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 6.0;
        final width = math.max(48.0, (constraints.maxWidth - 5 * gap) / 6);
        final textGrowth = math.max(
          0.0,
          MediaQuery.textScalerOf(context).scale(10) - 10,
        );
        return SizedBox(
          height: height + textGrowth * 2,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: count,
            separatorBuilder: (_, _) => const SizedBox(width: gap),
            itemBuilder: (_, index) =>
                SizedBox(width: width, child: itemBuilder(index)),
          ),
        );
      },
    );
  }

  Widget _shortcut({
    required String label,
    required IconData icon,
    required Color color,
    required bool selected,
    bool colorful = false,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(11),
            gradient: colorful || selected
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.alphaBlend(
                        color.withValues(alpha: selected ? .42 : .30),
                        _surface,
                      ),
                      _surface,
                    ],
                  )
                : null,
            border: Border.all(
              color: color.withValues(
                alpha: selected
                    ? .95
                    : colorful
                    ? .45
                    : .12,
              ),
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: .32),
                      blurRadius: 9,
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hero() {
    final featuredRoom = _featuredRoom;
    final count = _bannerCount;

    return Column(
      children: [
        AspectRatio(
          aspectRatio: 2.55,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: _surface,
              border: Border.all(color: const Color(0xFF643581)),
            ),
            child: NotificationListener<UserScrollNotification>(
              onNotification: (notification) {
                _draggingBanner =
                    notification.direction != ScrollDirection.idle;
                return false;
              },
              child: PageView.builder(
                controller: _bannerController,
                itemCount: count,
                onPageChanged: (index) => setState(() => _bannerIndex = index),
                itemBuilder: (context, index) {
                  if (index == 0 && featuredRoom != null) {
                    return _featuredCard(featuredRoom);
                  }
                  final banner =
                      _banners[index - (featuredRoom == null ? 0 : 1)];
                  return _image(_imageSource(banner));
                },
              ),
            ),
          ),
        ),
        if (count > 1)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Wrap(
              spacing: 5,
              children: List.generate(count, (index) {
                return Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: _bannerIndex == index
                        ? _purple
                        : const Color(0xFF666178),
                    shape: BoxShape.circle,
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }

  Widget _featuredCard(Map<String, dynamic> room) {
    return Stack(
      fit: StackFit.expand,
      children: [
        _image(_imageSource(room)),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0x320D0520),
                Colors.transparent,
                Color(0xED150722),
              ],
              stops: [0, .43, 1],
            ),
          ),
        ),
        Positioned(top: 9, left: 10, child: _streamBadges(room)),
        Positioned(
          right: 12,
          bottom: 12,
          child: Column(
            children: [
              Icon(
                Icons.favorite_rounded,
                size: 16,
                color: _pink.withValues(alpha: .65),
              ),
              const SizedBox(height: 3),
              const Icon(Icons.favorite_rounded, size: 20, color: _pink),
              const SizedBox(height: 8),
              const CircleAvatar(
                radius: 14,
                backgroundColor: Color(0xCC47204E),
                child: Icon(
                  Icons.card_giftcard_rounded,
                  size: 16,
                  color: _pink,
                ),
              ),
            ],
          ),
        ),
        Positioned(
          bottom: 10,
          left: 10,
          right: 49,
          child: Row(
            children: [
              _avatar(
                _text(room['host_image'], _imageSource(room)),
                size: 30,
                color: Colors.white,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            _roomHost(room),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (room['host_verified'] == true) ...[
                          const SizedBox(width: 3),
                          const Icon(
                            Icons.verified_rounded,
                            size: 12,
                            color: Color(0xFF39CEFF),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      _text(room['title'], 'Live now'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 10, color: _muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _streamBadges(Map<String, dynamic> room) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _badge('LIVE', icon: Icons.circle, color: _live),
        const SizedBox(width: 4),
        _badge(
          _compactCount(_viewerCount(room)),
          icon: Icons.visibility_rounded,
        ),
      ],
    );
  }

  Widget _badge(
    String label, {
    required IconData icon,
    Color color = const Color(0xB9201533),
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: icon == Icons.circle ? 5 : 11, color: Colors.white),
          const SizedBox(width: 3),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(
    String title,
    VoidCallback? onSeeAll, {
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 13, bottom: 6),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: _pink),
            const SizedBox(width: 5),
          ],
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (onSeeAll != null)
            InkWell(
              onTap: onSeeAll,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                child: Text(
                  'See All →',
                  style: TextStyle(
                    color: Color(0xFFE181FF),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _avatar(String source, {required double size, required Color color}) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(1.8),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [color, _pink]),
      ),
      child: ClipOval(child: _image(source)),
    );
  }

  String _creatorName(Map<String, dynamic> creator) =>
      _text(creator['full_name'] ?? creator['name'], 'Creator');

  Widget _creatorSection(List<Map<String, dynamic>> creators) {
    return Column(
      children: [
        _sectionHeader(
          'Trending Creators 🔥',
          () => _showList(
            'Trending Creators',
            creators
                .map(
                  (creator) => ListTile(
                    leading: _avatar(
                      _imageSource(creator),
                      size: 36,
                      color: _purple,
                    ),
                    title: Text(_creatorName(creator)),
                  ),
                )
                .toList(),
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) => SizedBox(
            height:
                84 +
                math.max(0.0, MediaQuery.textScalerOf(context).scale(10) - 10) *
                    4,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: creators.length,
              itemExtent: math.max(62.0, constraints.maxWidth / 5),
              itemBuilder: (context, index) {
                final creator = creators[index];
                final isLive = creator['is_live'] == true;
                final viewers = _viewerCount(creator);

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(bottom: isLive ? 3 : 0),
                            child: _avatar(
                              _imageSource(creator),
                              size: 46,
                              color:
                                  _categoryColors[index %
                                      _categoryColors.length],
                            ),
                          ),
                          if (isLive)
                            _badge('LIVE', icon: Icons.circle, color: _live),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _creatorName(creator),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (viewers > 0)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.visibility_rounded,
                              size: 10,
                              color: _muted,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              _compactCount(viewers),
                              style: const TextStyle(
                                color: _muted,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  IconData _categoryIcon(String category) => switch (category.toLowerCase()) {
    'music' => Icons.music_note_rounded,
    'chat' => Icons.forum_rounded,
    'dance' => Icons.directions_run_rounded,
    'gaming' || 'gamepad' => Icons.sports_esports_rounded,
    'talent' => Icons.star_rounded,
    'party' => Icons.celebration_rounded,
    'singing' || 'mic' => Icons.mic_rounded,
    'beauty' || 'sparkles' => Icons.auto_awesome_rounded,
    'comedy' || 'laugh' => Icons.mood_rounded,
    'sports' || 'trophy' => Icons.emoji_events_rounded,
    _ => Icons.grid_view_rounded,
  };

  void _chooseCategory(String? category) {
    setState(() {
      _category = _category == category ? null : category;
      _filter = 0;
    });
  }

  void _showCategories() {
    _showList('Live Categories', [
      ListTile(
        leading: const Icon(Icons.grid_view_rounded, color: _purple),
        title: const Text('All categories'),
        onTap: () {
          _chooseCategory(null);
          Navigator.pop(context);
        },
      ),
      ..._categories.map((category) {
        final name = _text(category['name'], 'Category');
        return ListTile(
          leading: Icon(
            _categoryIcon(_text(category['icon'], name)),
            color: _purple,
          ),
          title: Text(name),
          selected: _category == name,
          onTap: () {
            _chooseCategory(name);
            Navigator.pop(context);
          },
        );
      }),
    ]);
  }

  Widget _categorySection(List<Map<String, dynamic>> categories) {
    final shortcuts = categories
        .where((item) => _text(item['name']).toLowerCase() != 'all')
        .take(5)
        .toList();
    return Column(
      children: [
        _sectionHeader('Live Categories', _showCategories),
        _tileRow(
          count: shortcuts.length + 1,
          height: 48,
          itemBuilder: (index) {
            if (index == shortcuts.length) {
              return _shortcut(
                label: 'More',
                icon: Icons.grid_view_rounded,
                color: _purple,
                selected: false,
                colorful: true,
                onTap: _showCategories,
              );
            }

            final category = shortcuts[index];
            final name = _text(category['name'], 'Category');
            return _shortcut(
              label: name,
              icon: _categoryIcon(_text(category['icon'], name)),
              color: _categoryColors[index % _categoryColors.length],
              selected: _category == name,
              colorful: true,
              onTap: () => _chooseCategory(name),
            );
          },
        ),
      ],
    );
  }

  Widget _roomSection(List<Map<String, dynamic>> rooms) {
    return Column(
      children: [
        _sectionHeader(
          'Live Now (${rooms.length})',
          rooms.isEmpty
              ? null
              : () => _showList(
                  'Live Now',
                  rooms
                      .map(
                        (room) => ListTile(
                          leading: _avatar(
                            _imageSource(room),
                            size: 36,
                            color: _purple,
                          ),
                          title: Text(_roomHost(room)),
                          subtitle: Text(_text(room['title'], 'Live now')),
                          trailing: Text(_compactCount(_viewerCount(room))),
                        ),
                      )
                      .toList(),
                ),
          icon: Icons.circle,
        ),
        if (rooms.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Text(
              _query.isNotEmpty
                  ? 'No matching live streams.'
                  : 'No live streams in this feed yet.',
              style: const TextStyle(color: _muted),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: Responsive.gridCount(context),
              crossAxisSpacing: 7,
              mainAxisSpacing: 7,
              childAspectRatio: 1.18,
            ),
            itemCount: rooms.length,
            itemBuilder: (_, index) => _roomCard(rooms[index]),
          ),
      ],
    );
  }

  Widget _roomCard(Map<String, dynamic> room) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          _image(_imageSource(room)),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.center,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Color(0xEF100A22)],
              ),
            ),
          ),
          Positioned(top: 7, left: 7, child: _streamBadges(room)),
          Positioned(
            bottom: 7,
            left: 8,
            right: 7,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _roomHost(room),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
                Text(
                  _text(room['title'], 'Live now'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _muted, fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showList(String title, List<Widget> items) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _surface,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          children: [
            ListTile(
              title: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            ...items,
          ],
        ),
      ),
    );
  }
}
