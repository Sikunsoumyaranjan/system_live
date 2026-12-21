import 'dart:async';

import 'package:flutter/material.dart';
<<<<<<< Updated upstream
import 'package:get/get.dart';
import 'package:system_live/app/routes/app_routes.dart';
=======
import 'package:system_live/utils/responsive.dart';
import 'package:system_live/services/api_services.dart';
>>>>>>> Stashed changes

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color bg = Color(0xFF070619);
  static const Color card = Color(0xFF17132F);
  static const Color purple = Color(0xFF9B25FF);
  static const Color pink = Color(0xFFFF27C8);
  static const Color blue = Color(0xFF00CFFF);
  static const Color red = Color(0xFFFF1744);
  static const Color muted = Color(0xFFB9B4D0);

  int selectedTab = 0;
  int selectedCategory = 0;
  int selectedFilter = 0;
  int currentBanner = 0;

  bool isLoading = true;
  String? errorMessage;

  late final PageController bannerController;
  Timer? bannerTimer;

  // DATABASE DATA

  List<Map<String, dynamic>> banners = [];
  List<Map<String, dynamic>> categories = [];
  List<Map<String, dynamic>> creators = [];
  List<Map<String, dynamic>> liveRooms = [];

  // LOCAL BANNER FALLBACK

  final List<String> fallbackBanners = [
    'assets/creators/banner_01.png',
    'assets/creators/banner_02.png',
    'assets/creators/banner_03.png',
    'assets/creators/banner_04.png',
    'assets/creators/banner_05.png',
    'assets/creators/banner_06.png',
  ];

  final List<String> filters = [
    'For You',
    'Live',
    'Following',
    'Trending',
    'New',
    'Events',
  ];

  final List<Map<String, dynamic>> fallbackCategories = [
    {'name': 'All', 'icon': 'apps'},
    {'name': 'Music', 'icon': 'music'},
    {'name': 'Dance', 'icon': 'dance'},
    {'name': 'Chat', 'icon': 'chat'},
    {'name': 'Gaming', 'icon': 'gamepad'},
    {'name': 'Party', 'icon': 'party'},
    {'name': 'Singing', 'icon': 'mic'},
    {'name': 'Beauty', 'icon': 'sparkles'},
    {'name': 'Comedy', 'icon': 'laugh'},
    {'name': 'Sports', 'icon': 'trophy'},
  ];

  final List<Color> categoryColors = [
    const Color(0xFFFF27C8),
    const Color(0xFF9B25FF),
    const Color(0xFF00CFFF),
    const Color(0xFFFF9D32),
    const Color(0xFF36E0A1),
    const Color(0xFFFF4D78),
    const Color(0xFFFFD34E),
    const Color(0xFF5C8DFF),
    const Color(0xFFFF6B9D),
    const Color(0xFF26D9C1),
  ];

  final List<Map<String, dynamic>> fallbackCreators = [
    {'name': 'Pooja', 'image': 'assets/creators/host_pooja.jpg'},
    {'name': 'Riya', 'image': 'assets/creators/host_riya.jpg'},
    {'name': 'Aisha', 'image': 'assets/creators/host_aisha.jpg'},
    {'name': 'Neha', 'image': 'assets/creators/host_neha.jpg'},
  ];

  final List<Map<String, dynamic>> fallbackRooms = [
    {
      'name': 'Pooja Sharma',
      'title': 'Bollywood music night',
      'image': 'assets/creators/host_pooja.jpg',
      'viewers': '2.4K',
      'category': 'Music',
    },
    {
      'name': 'Riya Singh',
      'title': 'Let us talk ❤️',
      'image': 'assets/creators/host_riya.jpg',
      'viewers': '1.8K',
      'category': 'Chat',
    },
    {
      'name': 'Aisha Khan',
      'title': 'Dance with me',
      'image': 'assets/creators/host_aisha.jpg',
      'viewers': '3.2K',
      'category': 'Dance',
    },
    {
      'name': 'Neha Das',
      'title': 'Gaming and fun',
      'image': 'assets/creators/host_neha.jpg',
      'viewers': '950',
      'category': 'Gaming',
    },
  ];

  @override
  void initState() {
    super.initState();

    bannerController = PageController();

    loadHomeData();

    bannerTimer = Timer.periodic(
      const Duration(seconds: 4),
          (_) {
        if (!mounted || !bannerController.hasClients) return;

        final count = banners.isNotEmpty
            ? banners.length
            : fallbackBanners.length;

        if (count == 0) return;

        final next = (currentBanner + 1) % count;

        bannerController.animateToPage(
          next,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        );
      },
    );
  }

  @override
  void dispose() {
    bannerTimer?.cancel();
    bannerController.dispose();
    super.dispose();
  }

  // ==========================================
  // LOAD HOME DATA FROM NODE.JS BACKEND
  // ==========================================

  Future<void> loadHomeData() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final response = await ApiService.getHome();

      final data = response['data'];

      if (data is! Map) {
        throw Exception('Invalid home data received');
      }

      final newBanners = _toMapList(data['banners']);
      final newCategories = _toMapList(data['categories']);
      final newCreators = _toMapList(data['trendingCreators']);
      final newRooms = _toMapList(data['liveRooms']);

      if (!mounted) return;

      setState(() {
        banners = newBanners;
        categories = newCategories.isNotEmpty
            ? newCategories
            : fallbackCategories;

        creators = newCreators;
        liveRooms = newRooms;

        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = error.toString();
      });
    }
  }

  List<Map<String, dynamic>> _toMapList(dynamic value) {
    if (value is! List) return [];

    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  // ==========================================
  // HELPERS
  // ==========================================

  String _text(dynamic value, [String fallback = '']) {
    if (value == null) return fallback;

    final result = value.toString().trim();

    return result.isEmpty ? fallback : result;
  }

  String _formatViewers(dynamic value) {
    final number = int.tryParse(value?.toString() ?? '') ?? 0;

    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    }

    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }

    return number.toString();
  }

  IconData _categoryIcon(String value) {
    switch (value.toLowerCase()) {
      case 'music':
        return Icons.music_note_rounded;
      case 'dance':
        return Icons.sensors_rounded;
      case 'chat':
        return Icons.chat_bubble_rounded;
      case 'gamepad':
      case 'gaming':
        return Icons.sports_esports_rounded;
      case 'party':
        return Icons.celebration_rounded;
      case 'mic':
      case 'singing':
        return Icons.mic_rounded;
      case 'sparkles':
      case 'beauty':
        return Icons.face_retouching_natural;
      case 'laugh':
      case 'comedy':
        return Icons.mood_rounded;
      case 'trophy':
      case 'sports':
        return Icons.sports_soccer_rounded;
      default:
        return Icons.grid_view_rounded;
    }
  }

  Widget _networkOrAssetImage(
      String source, {
        BoxFit fit = BoxFit.cover,
        Widget? fallback,
      }) {
    if (source.startsWith('http://') ||
        source.startsWith('https://')) {
      return Image.network(
        source,
        fit: fit,
        errorBuilder: (_, __, ___) {
          return fallback ??
              Container(
                color: card,
                child: const Icon(
                  Icons.person,
                  color: Colors.white,
                ),
              );
        },
      );
    }

    if (source.startsWith('assets/')) {
      return Image.asset(
        source,
        fit: fit,
        errorBuilder: (_, __, ___) {
          return fallback ??
              Container(
                color: card,
                child: const Icon(
                  Icons.person,
                  color: Colors.white,
                ),
              );
        },
      );
    }

    return fallback ??
        Container(
          color: card,
          child: const Icon(
            Icons.person,
            color: Colors.white,
          ),
        );
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final s = Responsive.scale(context);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _topHeader(context),
            _searchBar(context),
            _filterTabs(context),
            _heroBanner(context),
            Expanded(
              child: RefreshIndicator(
                color: pink,
                backgroundColor: card,
                onRefresh: loadHomeData,
                child: ListView(
                  padding: EdgeInsets.only(bottom: 18 * s),
                  children: [
                    if (isLoading)
                      const LinearProgressIndicator(
                        color: pink,
                        backgroundColor: card,
                        minHeight: 2,
                      ),

                    if (errorMessage != null)
                      _errorWidget(context),

                    _trendingCreators(context),
                    _categoriesSection(context),
                    _liveRooms(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _bottomNavigation(context),
    );
  }

  // ==========================================
  // HEADER
  // ==========================================

  Widget _topHeader(BuildContext context) {
    final s = Responsive.scale(context);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 16 * s,
        vertical: 10 * s,
      ),
      child: Row(
        children: [
          Image.asset(
            'assets/creators/system_live_logo.png',
            width: 49 * s,
            height: 49 * s,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Icon(
              Icons.play_circle_fill_rounded,
              color: pink,
              size: 43 * s,
            ),
          ),
          SizedBox(width: 8 * s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'SYSTEM ',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19 * s,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1 * s,
                          ),
                        ),
                        TextSpan(
                          text: 'LIVE',
                          style: TextStyle(
                            color: pink,
                            fontSize: 19 * s,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1 * s,
                            shadows: [
                              Shadow(
                                color: pink.withOpacity(.85),
                                blurRadius: 12 * s,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 3 * s),
                Text(
                  'YOUR STAGE. YOUR WORLD.',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: muted,
                    fontSize: 8 * s,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2 * s,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 7 * s),
          _walletButton(context),
          SizedBox(width: 8 * s),
          _iconButton(context, Icons.notifications_none_rounded),
        ],
      ),
    );
  }

  Widget _walletButton(BuildContext context) {
    final s = Responsive.scale(context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 9 * s,
        vertical: 9 * s,
      ),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(25 * s),
        border: Border.all(color: purple.withOpacity(.8)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.diamond_rounded,
            color: const Color(0xFFFFD34E),
            size: 17 * s,
          ),
          SizedBox(width: 5 * s),
          Text(
            '2,450',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 11 * s,
            ),
          ),
          SizedBox(width: 5 * s),
          Icon(
            Icons.add_circle,
            color: pink,
            size: 18 * s,
          ),
        ],
      ),
    );
  }

  Widget _iconButton(BuildContext context, IconData icon) {
    final s = Responsive.scale(context);

    return Container(
      width: 38 * s,
      height: 38 * s,
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(13 * s),
      ),
      child: Icon(
        icon,
        color: Colors.white,
        size: 21 * s,
      ),
    );
  }

  // ==========================================
  // SEARCH
  // ==========================================

  Widget _searchBar(BuildContext context) {
    final s = Responsive.scale(context);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 16 * s,
        vertical: 7 * s,
      ),
      child: Container(
        height: 46 * s,
        padding: EdgeInsets.symmetric(horizontal: 13 * s),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(15 * s),
          border: Border.all(color: purple.withOpacity(.35)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.search,
              color: muted,
              size: 22 * s,
            ),
            SizedBox(width: 10 * s),
            Expanded(
              child: TextField(
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13 * s,
                ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Search creators, live rooms...',
                  hintStyle: TextStyle(
                    color: muted,
                    fontSize: 12 * s,
                  ),
                  isDense: true,
                ),
              ),
            ),
            Icon(
              Icons.tune_rounded,
              color: pink,
              size: 22 * s,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // FILTER TABS
  // ==========================================

  Widget _filterTabs(BuildContext context) {
    final s = Responsive.scale(context);

    return SizedBox(
      height: 47 * s,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 12 * s),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final selected = selectedFilter == index;

          return GestureDetector(
            onTap: () {
              setState(() => selectedFilter = index);
            },
            child: Container(
              margin: EdgeInsets.symmetric(
                horizontal: 4 * s,
                vertical: 5 * s,
              ),
              padding: EdgeInsets.symmetric(
                horizontal: 16 * s,
                vertical: 7 * s,
              ),
              decoration: BoxDecoration(
                gradient: selected
                    ? const LinearGradient(
                  colors: [purple, pink],
                )
                    : null,
                color: selected ? null : card,
                borderRadius: BorderRadius.circular(22 * s),
              ),
              child: Center(
                child: Text(
                  filters[index],
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12 * s,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ==========================================
  // AUTOMATIC BANNERS
  // ==========================================

  Widget _heroBanner(BuildContext context) {
    final s = Responsive.scale(context);

    final count = banners.isNotEmpty
        ? banners.length
        : fallbackBanners.length;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 14 * s,
        vertical: 8 * s,
      ),
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17 * s),
              child: PageView.builder(
                controller: bannerController,
                itemCount: count,
                onPageChanged: (index) {
                  setState(() => currentBanner = index);
                },
                itemBuilder: (context, index) {
                  final source = banners.isNotEmpty
                      ? _text(banners[index]['image_url'])
                      : fallbackBanners[index];

                  return _networkOrAssetImage(
                    source,
                    fit: BoxFit.cover,
                    fallback: Container(
                      color: card,
                      child: const Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          color: muted,
                          size: 35,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          SizedBox(height: 9 * s),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(count, (index) {
              final active = currentBanner == index;

              return GestureDetector(
                onTap: () {
                  bannerController.animateToPage(
                    index,
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOut,
                  );
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: EdgeInsets.symmetric(horizontal: 3 * s),
                  width: active ? 19 * s : 6 * s,
                  height: 6 * s,
                  decoration: BoxDecoration(
                    color: active
                        ? pink
                        : muted.withOpacity(.4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SECTION HEADER
  // ==========================================

  Widget _sectionHeader(
      BuildContext context,
      String title,
      String action,
      ) {
    final s = Responsive.scale(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16 * s,
        14 * s,
        16 * s,
        11 * s,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16 * s,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$title - See All demo'),
                ),
              );
            },
            child: Row(
              children: [
                Text(
                  action,
                  style: TextStyle(
                    color: pink,
                    fontSize: 12 * s,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: pink,
                  size: 19 * s,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TRENDING CREATORS
  // ==========================================

  Widget _trendingCreators(BuildContext context) {
    final s = Responsive.scale(context);

    final items = creators.isNotEmpty
        ? creators
        : fallbackCreators;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          context,
          'Trending Creators',
          'See All',
        ),
        SizedBox(
          height: 140 * s,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 12 * s),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final creator = items[index];

              final name = _text(
                creator['full_name'] ?? creator['name'],
                'Creator',
              );

              final image = _text(
                creator['profile_image'] ?? creator['image'],
              );

              return SizedBox(
                width: 85 * s,
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.all(2.5 * s),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [pink, purple, blue],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: pink.withOpacity(.35),
                            blurRadius: 13 * s,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 31 * s,
                        backgroundColor: card,
                        child: ClipOval(
                          child: SizedBox.expand(
                            child: _networkOrAssetImage(
                              image,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 7 * s),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11 * s,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2 * s),
                    Text(
                      creator['is_verified'] == true
                          ? 'Verified'
                          : 'Creator',
                      style: TextStyle(
                        color: muted,
                        fontSize: 10 * s,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ==========================================
  // CATEGORIES
  // ==========================================

  Widget _categoriesSection(BuildContext context) {
    final s = Responsive.scale(context);

    final items = categories.isNotEmpty
        ? categories
        : fallbackCategories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          context,
          'Explore Categories',
          'See All',
        ),
        SizedBox(
          height: 112 * s,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 12 * s),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];

              final name = _text(item['name'], 'Category');

              final selected = selectedCategory == index;

              final color = categoryColors[
              index % categoryColors.length];

              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedCategory = index;
                  });
                },
                child: SizedBox(
                  width: 78 * s,
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: selected ? 65 * s : 59 * s,
                        height: selected ? 65 * s : 59 * s,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [color, purple],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          border: Border.all(
                            color: selected
                                ? Colors.white
                                : color.withOpacity(.7),
                            width: selected ? 2 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: color.withOpacity(
                                selected ? .65 : .3,
                              ),
                              blurRadius: selected ? 19 : 11,
                              spreadRadius: selected ? 2 : 0,
                            ),
                          ],
                        ),
                        child: Icon(
                          _categoryIcon(
                            _text(item['icon'], name),
                          ),
                          color: Colors.white,
                          size: 25 * s,
                        ),
                      ),
                      SizedBox(height: 7 * s),
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selected ? color : Colors.white,
                          fontSize: 10 * s,
                          fontWeight: selected
                              ? FontWeight.bold
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ==========================================
  // LIVE ROOMS
  // ==========================================

  Widget _liveRooms(BuildContext context) {
    final s = Responsive.scale(context);
    final columns = Responsive.gridCount(context);

    final items = liveRooms.isNotEmpty
        ? liveRooms
        : (isLoading ? <Map<String, dynamic>>[] : fallbackRooms);

    final selectedName = categories.isNotEmpty &&
        selectedCategory < categories.length
        ? _text(categories[selectedCategory]['name'], 'All')
        : 'All';

    final filteredRooms = selectedCategory == 0
        ? items
        : items.where((room) {
      final roomCategory = _text(room['category']);

      // Current backend live_rooms table does not
      // contain a category field. Until it is added,
      // show rooms rather than hiding all of them.
      if (roomCategory.isEmpty) return true;

      return roomCategory.toLowerCase() ==
          selectedName.toLowerCase();
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          context,
          'Live Now',
          'See All',
        ),
        if (isLoading && filteredRooms.isEmpty)
          const Padding(
            padding: EdgeInsets.all(25),
            child: Center(
              child: CircularProgressIndicator(color: pink),
            ),
          )
        else if (filteredRooms.isEmpty)
          Padding(
            padding: EdgeInsets.all(25 * s),
            child: Center(
              child: Text(
                'No live rooms available right now.',
                style: TextStyle(
                  color: muted,
                  fontSize: 12 * s,
                ),
              ),
            ),
          )
        else
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12 * s),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredRooms.length,
              gridDelegate:
              SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 9 * s,
                mainAxisSpacing: 12 * s,
                childAspectRatio: .70,
              ),
              itemBuilder: (context, index) {
                return _liveCard(
                  context,
                  filteredRooms[index],
                );
              },
            ),
          ),
      ],
    );
  }

  // ==========================================
  // LIVE CARD
  // ==========================================

  Widget _liveCard(
      BuildContext context,
      Map<String, dynamic> room,
      ) {
    final s = Responsive.scale(context);

    final name = _text(
      room['host_name'] ?? room['name'],
      'SYSTEM LIVE Creator',
    );

    final title = _text(
      room['title'],
      'Live now',
    );

    final image = _text(
      room['thumbnail_url'] ??
          room['host_image'] ??
          room['image'],
    );

    final viewers = _formatViewers(
      room['viewer_count'] ?? room['viewers'],
    );

    return Container(
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(15 * s),
        border: Border.all(
          color: purple.withOpacity(.3),
        ),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(.10),
            blurRadius: 10 * s,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                _networkOrAssetImage(
                  image,
                  fit: BoxFit.cover,
                  fallback: Container(
                    color: purple.withOpacity(.2),
                    child: Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 45 * s,
                    ),
                  ),
                ),
                Positioned(
                  top: 8 * s,
                  left: 8 * s,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8 * s,
                      vertical: 4 * s,
                    ),
                    decoration: BoxDecoration(
                      color: red,
                      borderRadius: BorderRadius.circular(5 * s),
                    ),
                    child: Text(
                      'LIVE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9 * s,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 8 * s,
                  right: 8 * s,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 6 * s,
                      vertical: 4 * s,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(.7),
                      borderRadius: BorderRadius.circular(10 * s),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.remove_red_eye,
                          color: Colors.white,
                          size: 11 * s,
                        ),
                        SizedBox(width: 4 * s),
                        Text(
                          viewers,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9 * s,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(8 * s),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11 * s,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4 * s),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: muted,
                    fontSize: 9 * s,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // ERROR MESSAGE
  // ==========================================

  Widget _errorWidget(BuildContext context) {
    final s = Responsive.scale(context);

    return Padding(
      padding: EdgeInsets.all(12 * s),
      child: Container(
        padding: EdgeInsets.all(12 * s),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(12 * s),
          border: Border.all(color: red.withOpacity(.5)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.wifi_off_rounded,
              color: red,
              size: 22 * s,
            ),
            SizedBox(width: 10 * s),
            Expanded(
              child: Text(
                'Unable to load live data. Check your connection.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11 * s,
                ),
              ),
            ),
            TextButton(
              onPressed: loadHomeData,
              child: const Text(
                'Retry',
                style: TextStyle(color: pink),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // BOTTOM NAVIGATION
  // ==========================================

  Widget _bottomNavigation(BuildContext context) {
    final s = Responsive.scale(context);

    return SafeArea(
      top: false,
      child: Container(
        height: 67 * s,
        decoration: BoxDecoration(
          color: const Color(0xFF100B24),
          border: Border(
            top: BorderSide(
              color: purple.withOpacity(.3),
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(
              context,
              Icons.home_rounded,
              'Home',
              0,
            ),
            _navItem(
              context,
              Icons.explore_rounded,
              'Explore',
              1,
            ),
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Go Live demo button'),
                  ),
                );
              },
              child: Container(
                width: 50 * s,
                height: 50 * s,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [pink, purple, blue],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: pink.withOpacity(.35),
                      blurRadius: 13 * s,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.videocam_rounded,
                  color: Colors.white,
                  size: 25 * s,
                ),
              ),
            ),
<<<<<<< Updated upstream
          ),
          _navItem(Icons.chat_bubble_outline, 'Messages', 3),
          _navItem(
            Icons.person_outline,
            'Profile',
            4,
            onTap: () => Get.toNamed(AppRoutes.login),
          ),
        ],
=======
            _navItem(
              context,
              Icons.message_rounded,
              'Messages',
              2,
            ),
            _navItem(
              context,
              Icons.person_rounded,
              'Profile',
              3,
            ),
          ],
        ),
>>>>>>> Stashed changes
      ),
    );
  }

<<<<<<< Updated upstream
  Widget _navItem(IconData icon, String label, int index, {VoidCallback? onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap ?? () => setState(() => selectedTab = index),
=======
  Widget _navItem(
      BuildContext context,
      IconData icon,
      String label,
      int index,
      ) {
    final s = Responsive.scale(context);
    final selected = selectedTab == index;

    return GestureDetector(
      onTap: () {
        setState(() => selectedTab = index);
      },
      child: SizedBox(
        width: 62 * s,
>>>>>>> Stashed changes
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 21 * s,
              color: selected ? pink : muted,
            ),
            SizedBox(height: 3 * s),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9 * s,
                color: selected ? pink : muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}