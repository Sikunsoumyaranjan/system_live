import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:system_live/app/widgets/discovery_header.dart';
import 'package:system_live/services/api_services.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, required this.onOpenProfile});

  final VoidCallback onOpenProfile;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

enum _ExploreTab {
  live('Live Streams', 'live streams'),
  creators('Creators', 'creators'),
  videos('Videos', 'videos');

  const _ExploreTab(this.label, this.plural);

  final String label;
  final String plural;
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const _background = Color(0xFF070617);
  static const _surface = Color(0xFF18152E);
  static const _purple = Color(0xFFAD46FF);
  static const _pink = Color(0xFFFF66DB);
  static const _blue = Color(0xFF35D1FF);
  static const _muted = Color(0xFFBFB6D5);
  static const _live = Color(0xFFE91D52);

  static const _categories = [
    (
      name: 'Live',
      icon: Icons.local_fire_department_rounded,
      color: Color(0xFFFF9D50),
    ),
    (name: 'Music', icon: Icons.music_note_rounded, color: _purple),
    (name: 'Chat', icon: Icons.forum_rounded, color: Color(0xFF68ADFF)),
    (name: 'Dance', icon: Icons.directions_run_rounded, color: _pink),
    (name: 'Gaming', icon: Icons.sports_esports_rounded, color: _blue),
    (name: 'Talent', icon: Icons.star_rounded, color: Color(0xFFFFBF56)),
  ];

  static const _hashtags = [
    (
      label: '#LiveStream',
      category: 'Live',
      icon: Icons.local_fire_department_rounded,
    ),
    (label: '#Dance', category: 'Dance', icon: Icons.directions_run_rounded),
    (label: '#Music', category: 'Music', icon: Icons.music_note_rounded),
    (label: '#Chat', category: 'Chat', icon: Icons.forum_rounded),
    (label: '#Talent', category: 'Talent', icon: Icons.star_rounded),
    (label: '#Gaming', category: 'Gaming', icon: Icons.sports_esports_rounded),
  ];

  static const _sampleCreators = [
    _Entry(
      name: 'Riya_07',
      detail: '@riya_07',
      category: 'Music',
      image: 'assets/creators/creator_04.jpg',
      count: 258000,
      verified: true,
      live: true,
    ),
    _Entry(
      name: 'NehaLive',
      detail: '@nehalive',
      category: 'Dance',
      image: 'assets/creators/creator_07.jpg',
      count: 186000,
      verified: true,
    ),
    _Entry(
      name: 'Pooja_24',
      detail: '@pooja_24',
      category: 'Music',
      image: 'assets/creators/creator_02.jpg',
      count: 142000,
      verified: true,
    ),
    _Entry(
      name: 'Sara_Official',
      detail: '@sara_official',
      category: 'Talent',
      image: 'assets/creators/creator_06.jpg',
      count: 98400,
      verified: true,
    ),
    _Entry(
      name: 'Kirti_Live',
      detail: '@kirti_live',
      category: 'Gaming',
      image: 'assets/creators/creator_09.jpg',
      count: 76200,
      verified: true,
    ),
  ];

  static const _sampleStreams = [
    _Entry(
      name: 'Ananya_Live',
      detail: 'Chat • Q&A',
      category: 'Chat',
      image: 'assets/creators/banner_creator.jpg',
      avatar: 'assets/creators/creator_07.jpg',
      count: 8600,
      verified: true,
      live: true,
    ),
    _Entry(
      name: 'Megha_24',
      detail: 'Music • Fun',
      category: 'Music',
      image: 'assets/creators/creator_04.jpg',
      count: 4200,
      verified: true,
      live: true,
    ),
    _Entry(
      name: 'NehaLive',
      detail: 'Dance practice',
      category: 'Dance',
      image: 'assets/creators/creator_07.jpg',
      count: 3100,
      verified: true,
      live: true,
    ),
    _Entry(
      name: 'Kirti_Live',
      detail: 'Gaming night',
      category: 'Gaming',
      image: 'assets/creators/creator_09.jpg',
      count: 950,
      live: true,
    ),
  ];

  static const _sampleVideos = [
    _Entry(
      name: 'Dance challenge',
      detail: 'NehaLive',
      category: 'Dance',
      image: 'assets/creators/creator_07.jpg',
      count: 8200,
    ),
    _Entry(
      name: 'Music and happiness',
      detail: 'Pooja_24',
      category: 'Music',
      image: 'assets/creators/creator_02.jpg',
      count: 21000,
    ),
    _Entry(
      name: 'Chat highlights',
      detail: 'Ananya_Live',
      category: 'Chat',
      image: 'assets/creators/banner_creator.jpg',
      count: 12500,
    ),
    _Entry(
      name: 'Talent spotlight',
      detail: 'Sara_Official',
      category: 'Talent',
      image: 'assets/creators/creator_06.jpg',
      count: 6700,
    ),
  ];

  final _search = TextEditingController();
  _ExploreTab _tab = _ExploreTab.live;
  String? _category;
  String? _hashtag;
  List<_Entry> _creators = _sampleCreators;
  List<_Entry> _streams = _sampleStreams;
  List<String> _apiCategories = [];
  bool _loading = false;
  bool _preview = true;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final response = await ApiService.getHome();
      final data = response['data'];
      if (data is! Map) throw const FormatException('Invalid Explore response');

      final rooms = _rows(data['liveRooms']);
      final liveHostIds = rooms
          .map((room) => _value(room['host_id']))
          .where((id) => id.isNotEmpty)
          .toSet();
      final creators = _rows(data['trendingCreators'])
          .map(
            (creator) => _Entry(
              name: _value(creator['full_name'] ?? creator['name'], 'Creator'),
              detail: _value(creator['username']),
              category: _value(creator['category']),
              image: _value(
                creator['profile_image'] ??
                    creator['image_url'] ??
                    creator['image'],
              ),
              count: _count(creator['followers_count'] ?? creator['followers']),
              verified: creator['is_verified'] == true,
              live: liveHostIds.contains(_value(creator['id'])),
            ),
          )
          .toList();
      final streams = rooms
          .map(
            (room) => _Entry(
              name: _value(room['host_name'] ?? room['name'], 'Creator'),
              detail: _value(room['title'], 'Live now'),
              category: _value(room['category']),
              image: _value(
                room['thumbnail_url'] ??
                    room['image_url'] ??
                    room['image'] ??
                    room['host_image'],
              ),
              avatar: _value(room['host_image']),
              count: _count(room['viewer_count'] ?? room['viewers']),
              verified: room['host_verified'] == true,
              live: true,
            ),
          )
          .toList();
      final categories = _rows(data['categories'])
          .map((category) => _value(category['name']))
          .where((name) => name.isNotEmpty && name.toLowerCase() != 'all')
          .toList();
      if (!mounted) return;
      setState(() {
        _creators = creators;
        _streams = streams;
        _apiCategories = categories;
        _preview = false;
        _loadFailed = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  static Iterable<Map> _rows(dynamic value) =>
      value is List ? value.whereType<Map>() : const [];
  static String _value(dynamic value, [String fallback = '']) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? fallback : text;
  }

  static int _count(dynamic value) => int.tryParse(_value(value)) ?? 0;
  static String _compact(int value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '')}K';
    }
    return '$value';
  }

  bool _matchesCategory(_Entry entry, String category) {
    final topic = category.toLowerCase();
    return entry.category.toLowerCase() == topic ||
        entry.detail.toLowerCase().contains(topic);
  }

  List<_Entry> _filter(List<_Entry> entries) {
    final query = _search.text.trim().toLowerCase().replaceFirst('#', '');
    final category = _category;
    return entries.where((entry) {
      if (category != null && !_matchesCategory(entry, category)) return false;
      if (_hashtag == '#LiveStream' && !entry.live) return false;
      if (query == 'livestream') return entry.live;
      return [
        entry.name,
        entry.detail,
        entry.category,
      ].any((value) => value.toLowerCase().contains(query));
    }).toList();
  }

  void _selectCategory(String? category, {String? hashtag}) {
    setState(() {
      _category = category;
      _hashtag = hashtag;
    });
  }

  void _clearSearch() {
    _search.clear();
    setState(() {
      _category = null;
      _hashtag = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final entries = _filter(switch (_tab) {
      _ExploreTab.live => _streams,
      _ExploreTab.creators => _creators,
      _ExploreTab.videos => _sampleVideos,
    });
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: RefreshIndicator(
              onRefresh: _load,
              color: _pink,
              backgroundColor: _surface,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 16),
                physics: const AlwaysScrollableScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  DiscoveryHeader(onOpenProfile: widget.onOpenProfile),
                  const SizedBox(height: 8),
                  const Text(
                    'Explore',
                    style: TextStyle(
                      color: Color(0xFFE9CBFF),
                      fontSize: 25,
                      letterSpacing: -.5,
                      height: 1.1,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Discover creators, live streams and trending content',
                    style: TextStyle(color: _muted, fontSize: 11),
                  ),
                  const SizedBox(height: 12),
                  _searchBar(),
                  _heading(
                    'Popular Categories',
                    () => _showCategories('Popular Categories'),
                  ),
                  _categoryRow(),
                  _heading('Trending Hashtags', _showHashtags),
                  _hashtagRow(),
                  _heading(
                    'Recommended Creators',
                    () => setState(() => _tab = _ExploreTab.creators),
                  ),
                  _creatorStrip(),
                  const SizedBox(height: 10),
                  _tabBar(),
                  const SizedBox(height: 9),
                  if (_tab == _ExploreTab.videos || _preview)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _tab == _ExploreTab.videos
                                  ? 'Video previews'
                                  : 'Preview content',
                              style: const TextStyle(
                                color: _muted,
                                fontSize: 10,
                              ),
                            ),
                          ),
                          if (_loadFailed && !_loading)
                            InkWell(
                              onTap: _load,
                              child: const Text(
                                'Retry live data',
                                style: TextStyle(color: _pink, fontSize: 10),
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (_loading && entries.isEmpty)
                    const Center(child: CircularProgressIndicator(color: _pink))
                  else if (entries.isEmpty)
                    _emptyState()
                  else if (_tab == _ExploreTab.creators)
                    ...entries.map(_creatorListItem)
                  else
                    _mediaGrid(entries),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _searchBar() => Row(
    children: [
      Expanded(
        child: TextField(
          key: const ValueKey('explore-search'),
          controller: _search,
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.search,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: const Color(0xFF242039),
            hintText: 'Search creators, streams, hashtags…',
            hintStyle: const TextStyle(color: _muted, fontSize: 12),
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
            prefixIcon: const Icon(
              Icons.search_rounded,
              size: 20,
              color: _muted,
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 38),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear Explore search',
                    icon: const Icon(Icons.close_rounded, size: 16),
                    onPressed: () {
                      _search.clear();
                      setState(() {});
                    },
                  ),
            suffixIconConstraints: const BoxConstraints(
              minWidth: 34,
              minHeight: 34,
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Color(0xFF624491)),
              borderRadius: BorderRadius.circular(24),
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
          ),
        ),
      ),
      const SizedBox(width: 7),
      IconButton(
        tooltip: 'Explore filters',
        onPressed: () => _showCategories('Explore filters'),
        style: IconButton.styleFrom(
          backgroundColor: _surface,
          side: const BorderSide(color: Color(0xFF553776)),
        ),
        icon: const Icon(Icons.tune_rounded, size: 20),
      ),
    ],
  );

  Widget _heading(String name, VoidCallback seeAll) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 6),
    child: Row(
      children: [
        Expanded(
          child: Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        InkWell(
          onTap: seeAll,
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 2, vertical: 3),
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

  Widget _categoryRow() => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 6.0;
      final width = math.max(52.0, (constraints.maxWidth - 5 * gap) / 6);
      final textGrowth = math.max(
        0.0,
        MediaQuery.textScalerOf(context).scale(10) - 10,
      );
      return SizedBox(
        height: 62 + textGrowth * 4,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _categories.length,
          separatorBuilder: (_, _) => const SizedBox(width: gap),
          itemBuilder: (_, index) {
            final category = _categories[index];
            final name = index == 0 ? null : category.name;
            final selected = _category == name && _hashtag == null;
            final count = name == null
                ? _streams.length
                : _streams.where((item) => _matchesCategory(item, name)).length;
            return SizedBox(
              width: width,
              child: Semantics(
                button: true,
                selected: selected,
                child: InkWell(
                  borderRadius: BorderRadius.circular(11),
                  onTap: () => _selectCategory(name),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(11),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color.alphaBlend(
                            category.color.withValues(
                              alpha: selected ? .31 : .18,
                            ),
                            _surface,
                          ),
                          _surface,
                        ],
                      ),
                      border: Border.all(
                        color: selected
                            ? _pink
                            : category.color.withValues(alpha: .27),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(category.icon, size: 22, color: category.color),
                        const SizedBox(height: 3),
                        Text(
                          category.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '($count)',
                          style: const TextStyle(color: _muted, fontSize: 9),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
    },
  );

  Widget _hashtagRow() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final tag in _hashtags)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Semantics(
              button: true,
              selected: _hashtag == tag.label,
              child: Material(
                color: _hashtag == tag.label
                    ? const Color(0xFF522064)
                    : _surface,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: _hashtag == tag.label
                        ? _pink
                        : const Color(0xFF75449F),
                  ),
                ),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: () {
                    final selected = _hashtag != tag.label;
                    _selectCategory(
                      selected && tag.category != 'Live' ? tag.category : null,
                      hashtag: selected ? tag.label : null,
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    child: Row(
                      children: [
                        Icon(tag.icon, color: _pink, size: 13),
                        const SizedBox(width: 3),
                        Text(
                          tag.label,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _creatorStrip() {
    if (_creators.isEmpty) {
      return const Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'No recommendations yet.',
          style: TextStyle(color: _muted, fontSize: 11),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final textGrowth = math.max(
          0.0,
          MediaQuery.textScalerOf(context).scale(10) - 10,
        );
        return SizedBox(
          height: 82 + textGrowth * 4,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemExtent: math.max(61.0, constraints.maxWidth / 5),
            itemCount: _creators.length,
            itemBuilder: (_, index) {
              final creator = _creators[index];
              const rings = [
                _purple,
                Color(0xFFFFAF55),
                _pink,
                _purple,
                Color(0xFFFF9772),
              ];
              return InkWell(
                onTap: () => _showEntry(creator, _ExploreTab.creators),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(
                              bottom: creator.live ? 3 : 0,
                            ),
                            child: _avatar(
                              creator.image,
                              size: 46,
                              color: rings[index % rings.length],
                            ),
                          ),
                          if (creator.live)
                            _pill('LIVE', Icons.circle, color: _live),
                        ],
                      ),
                      const SizedBox(height: 3),
                      _name(creator, fontSize: 10),
                      if (creator.count > 0)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.person_outline_rounded,
                              size: 10,
                              color: _muted,
                            ),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                _compact(creator.count),
                                maxLines: 1,
                                style: const TextStyle(
                                  color: _muted,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _tabBar() => Container(
    decoration: BoxDecoration(
      color: _surface,
      borderRadius: BorderRadius.circular(23),
      border: Border.all(color: const Color(0xFF442F60)),
    ),
    child: Row(
      children: [
        for (final tab in _ExploreTab.values)
          Expanded(
            child: Semantics(
              button: true,
              selected: tab == _tab,
              child: InkWell(
                borderRadius: BorderRadius.circular(23),
                onTap: () => setState(() => _tab = tab),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 170),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    vertical: 9,
                    horizontal: 3,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(23),
                    gradient: tab == _tab
                        ? const LinearGradient(
                            colors: [
                              _purple,
                              Color(0xFF425DFA),
                              Color(0xFF05BFE9),
                            ],
                          )
                        : null,
                  ),
                  child: Text(
                    tab.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _emptyState() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 18),
    child: Column(
      children: [
        Text(
          'No ${_tab.plural} match your filters.',
          style: const TextStyle(color: _muted),
        ),
        if (_search.text.isNotEmpty || _category != null || _hashtag != null)
          TextButton(
            onPressed: _clearSearch,
            child: const Text('Clear filters'),
          ),
      ],
    ),
  );

  Widget _creatorListItem(_Entry creator) => ListTile(
    onTap: () => _showEntry(creator, _ExploreTab.creators),
    leading: _avatar(creator.image, size: 39),
    title: Align(alignment: Alignment.centerLeft, child: _name(creator)),
    subtitle: creator.detail.isEmpty
        ? null
        : Text(creator.detail, style: const TextStyle(color: _muted)),
    trailing: creator.live ? _pill('LIVE', Icons.circle, color: _live) : null,
  );

  Widget _mediaGrid(List<_Entry> entries) => LayoutBuilder(
    builder: (context, constraints) => GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: constraints.maxWidth >= 620
            ? 4
            : constraints.maxWidth >= 460
            ? 3
            : 2,
        crossAxisSpacing: 7,
        mainAxisSpacing: 7,
        childAspectRatio: 1.55,
      ),
      itemCount: entries.length,
      itemBuilder: (_, index) => _mediaCard(entries[index]),
    ),
  );

  Widget _mediaCard(_Entry entry) {
    final isLive = _tab == _ExploreTab.live;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: GestureDetector(
        onTap: () => _showEntry(entry, _tab),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _image(entry.image),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x4A120921),
                    Colors.transparent,
                    Color(0xEF130922),
                  ],
                  stops: [0, .34, 1],
                ),
              ),
            ),
            Positioned(
              top: 6,
              left: 6,
              child: Row(
                children: [
                  if (isLive) ...[
                    _pill('LIVE', Icons.circle, color: _live),
                    const SizedBox(width: 4),
                  ],
                  _pill(_compact(entry.count), Icons.visibility_rounded),
                ],
              ),
            ),
            if (!isLive)
              const Center(
                child: Icon(
                  Icons.play_circle_fill_rounded,
                  size: 28,
                  color: Colors.white,
                ),
              ),
            Positioned(
              bottom: 7,
              left: 7,
              right: 7,
              child: Row(
                children: [
                  if (isLive) ...[
                    _avatar(
                      entry.avatar.isEmpty ? entry.image : entry.avatar,
                      size: 24,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 5),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _name(entry, fontSize: 11),
                        Text(
                          entry.detail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 9, color: _muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _name(_Entry entry, {double fontSize = 13}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Flexible(
        child: Text(
          entry.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white,
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      if (entry.verified) ...[
        const SizedBox(width: 2),
        Icon(Icons.verified_rounded, size: fontSize, color: _blue),
      ],
    ],
  );

  Widget _pill(
    String text,
    IconData icon, {
    Color color = const Color(0xC321172F),
  }) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(7),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: icon == Icons.circle ? 5 : 10, color: Colors.white),
        const SizedBox(width: 3),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 8,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );

  Widget _avatar(String image, {required double size, Color color = _purple}) =>
      Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(1.6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(colors: [color, _pink]),
        ),
        child: ClipOval(child: _image(image)),
      );

  Widget _image(String source) {
    Widget fallback() => const ColoredBox(
      color: _surface,
      child: Center(child: Icon(Icons.person_rounded, color: _muted)),
    );

    if (source.startsWith('http://') || source.startsWith('https://')) {
      return Image.network(
        source,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback(),
      );
    }
    if (source.startsWith('assets/')) {
      return Image.asset(
        source,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback(),
      );
    }
    return fallback();
  }

  void _showCategories(String title) {
    final categories = {
      ..._categories.skip(1).map((item) => item.name),
      ..._apiCategories.where((name) => name.toLowerCase() != 'live'),
    };
    _showSheet(
      title,
      (sheetContext) => [
        ListTile(
          title: const Text('All categories'),
          selected: _category == null,
          onTap: () {
            _selectCategory(null);
            Navigator.pop(sheetContext);
          },
        ),
        for (final category in categories)
          ListTile(
            title: Text(category),
            selected: _category == category,
            onTap: () {
              _selectCategory(category);
              Navigator.pop(sheetContext);
            },
          ),
      ],
    );
  }

  void _showHashtags() => _showSheet(
    'Trending Hashtags',
    (sheetContext) => [
      for (final tag in _hashtags)
        ListTile(
          leading: Icon(tag.icon, color: _pink),
          title: Text(tag.label),
          selected: _hashtag == tag.label,
          onTap: () {
            _selectCategory(
              tag.category == 'Live' ? null : tag.category,
              hashtag: tag.label,
            );
            Navigator.pop(sheetContext);
          },
        ),
    ],
  );

  void _showEntry(_Entry entry, _ExploreTab tab) {
    final detail = switch (tab) {
      _ExploreTab.live =>
        'Live playback will be available when live rooms are connected.',
      _ExploreTab.videos => 'Video playback is unavailable in this preview.',
      _ExploreTab.creators =>
        entry.count > 0 ? '${_compact(entry.count)} followers' : 'Creator',
    };
    _showSheet(
      entry.name,
      (context) => [
        if (entry.detail.isNotEmpty) ListTile(title: Text(entry.detail)),
        ListTile(subtitle: Text(detail)),
      ],
    );
  }

  void _showSheet(String title, List<Widget> Function(BuildContext) items) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _surface,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          children: [
            ListTile(
              title: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            ...items(context),
          ],
        ),
      ),
    );
  }
}

class _Entry {
  const _Entry({
    required this.name,
    required this.detail,
    required this.category,
    required this.image,
    this.avatar = '',
    this.count = 0,
    this.verified = false,
    this.live = false,
  });

  final String name;
  final String detail;
  final String category;
  final String image;
  final String avatar;
  final int count;
  final bool verified;
  final bool live;
}
