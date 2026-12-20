import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_live/app/routes/app_routes.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color bg = Color(0xFF080512);
  static const Color panel = Color(0xFF171027);
  static const Color pink = Color(0xFFFF16C8);
  static const Color purple = Color(0xFF9B22FF);
  static const Color blue = Color(0xFF00C8FF);
  static const Color muted = Color(0xFFB8AEC8);
  static const Color liveRed = Color(0xFFFF0000);

  int selectedTab = 0;
  int currentBanner = 0;

  final PageController bannerController = PageController();
  final TextEditingController searchController = TextEditingController();
  Timer? bannerTimer;

  final List<String> banners = [
    'assets/creators/banner_01.png',
    'assets/creators/banner_02.png',
    'assets/creators/banner_03.png',
    'assets/creators/banner_04.png',
    'assets/creators/banner_05.png',
    'assets/creators/banner_06.png',
  ];

  final List<Map<String, dynamic>> categories = [
    {'name': 'Comedy', 'icon': Icons.theater_comedy, 'color': Color(0xFFFF00D4)},
    {'name': 'Dance', 'icon': Icons.accessibility_new, 'color': Color(0xFFFF7538)},
    {'name': 'Music', 'icon': Icons.music_note, 'color': Color(0xFF00D9FF)},
    {'name': 'Chat', 'icon': Icons.chat, 'color': Color(0xFFFF00D4)},
    {'name': 'Friendship', 'icon': Icons.groups, 'color': Color(0xFFFF873C)},
    {'name': 'Quiz', 'icon': Icons.help, 'color': Color(0xFF9B35FF)},
    {'name': 'Tambola', 'icon': Icons.grid_view, 'color': Color(0xFFFF7838)},
    {'name': 'Antakshari', 'icon': Icons.text_fields, 'color': Color(0xFF9B35FF)},
    {'name': 'More', 'icon': Icons.apps, 'color': Color(0xFFB34DFF)},
  ];

  // Sample live creators
  final List<Map<String, String>> liveHosts = [
    {
      'name': 'Pooja Live',
      'views': '2.4K',
      'image': 'assets/creators/host_pooja.jpg',
    },
    {
      'name': 'Riya_Official',
      'views': '1.8K',
      'image': 'assets/creators/host_riya.jpg',
    },
    {
      'name': 'Aisha Live',
      'views': '3.2K',
      'image': 'assets/creators/host_aisha.jpg',
    },
    {
      'name': 'Neha_Singh',
      'views': '1.1K',
      'image': 'assets/creators/host_neha.jpg',
    },
  ];

  // Add more creators to these lists to populate the See All pages.
  final List<Map<String, String>> popularHosts = [
    {'name': 'Simran', 'image': 'assets/creators/host_pooja.jpg'},
    {'name': 'Kavya', 'image': 'assets/creators/host_riya.jpg'},
    {'name': 'Meera', 'image': 'assets/creators/host_aisha.jpg'},
    {'name': 'Anjali', 'image': 'assets/creators/host_neha.jpg'},
    {'name': 'Pooja', 'image': 'assets/creators/host_pooja.jpg'},
    {'name': 'Riya', 'image': 'assets/creators/host_riya.jpg'},
    {'name': 'Aisha', 'image': 'assets/creators/host_aisha.jpg'},
    {'name': 'Neha', 'image': 'assets/creators/host_neha.jpg'},
  ];

  final List<Map<String, String>> followedHosts = [
    {'name': 'Priya', 'image': 'assets/creators/host_riya.jpg'},
    {'name': 'Ritu', 'image': 'assets/creators/host_aisha.jpg'},
    {'name': 'Nikita', 'image': 'assets/creators/host_pooja.jpg'},
    {'name': 'Sonal', 'image': 'assets/creators/host_neha.jpg'},
    {'name': 'Kavya', 'image': 'assets/creators/host_riya.jpg'},
    {'name': 'Meera', 'image': 'assets/creators/host_aisha.jpg'},
    {'name': 'Simran', 'image': 'assets/creators/host_pooja.jpg'},
    {'name': 'Anjali', 'image': 'assets/creators/host_neha.jpg'},
  ];

  @override
  void initState() {
    super.initState();

    bannerTimer = Timer.periodic(
      const Duration(seconds: 4),
          (_) {
        if (!mounted || !bannerController.hasClients) return;

        final next = (currentBanner + 1) % banners.length;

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
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Fixed header
            _topBar(),

            // Fixed promotional banner
            _bannerSlider(),

            // Only this section scrolls
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _categoryStrip(),
                  _sectionHeader('🔥 Live Now'),
                  _liveGrid(),
                  _featureCards(),
                  _hostPanels(),
                  _videoRooms(),
                  _audioRooms(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _bottomNavigation(),
    );
  }

  // TOP HEADER

  Widget _topBar() {
    return Container(
      height: 66,
      padding: const EdgeInsets.symmetric(horizontal: 13),
      decoration: const BoxDecoration(
        color: Color(0xFF0B0718),
        border: Border(
          bottom: BorderSide(color: Color(0xFF38204B)),
        ),
      ),
      child: Row(
        children: [
          const Text(
            'SYSTEM',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              letterSpacing: -1,
            ),
          ),
          const Text(
            ' LIVE',
            style: TextStyle(
              color: pink,
              fontSize: 20,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                color: panel,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: purple),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 10),
                  const Icon(Icons.search, color: Colors.white, size: 21),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      controller: searchController,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                      ),
                      cursorColor: pink,
                      decoration: const InputDecoration(
                        hintText: 'Search users, hosts, rooms...',
                        hintStyle: TextStyle(
                          color: muted,
                          fontSize: 11,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(
                Icons.notifications_none,
                color: Colors.white,
                size: 28,
              ),
              Positioned(
                right: -5,
                top: -5,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF315D),
                    shape: BoxShape.circle,
                  ),
                  child: const Text(
                    '12',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 10),
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: pink, width: 1.5),
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/creators/host_pooja.jpg',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.person,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // FIXED BANNER SLIDER

  Widget _bannerSlider() {
    return Container(
      margin: const EdgeInsets.fromLTRB(15, 12, 15, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: pink, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.35),
            blurRadius: 15,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PageView.builder(
                controller: bannerController,
                itemCount: banners.length,
                onPageChanged: (index) {
                  setState(() => currentBanner = index);
                },
                itemBuilder: (context, index) {
                  return Image.asset(
                    banners[index],
                    fit: BoxFit.contain,
                    width: double.infinity,
                    height: double.infinity,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFF26004E),
                      alignment: Alignment.center,
                      child: const Text(
                        'Banner image not found',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  );
                },
              ),
              Positioned(
                bottom: 8,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    banners.length,
                        (index) {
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
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: active ? 18 : 8,
                          height: 7,
                          decoration: BoxDecoration(
                            color: active ? Colors.white : Colors.white54,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // CATEGORY STRIP

  Widget _categoryStrip() {
    return SizedBox(
      height: 112,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];

          return SizedBox(
            width: 76,
            child: Column(
              children: [
                Container(
                  width: 66,
                  height: 66,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        category['color'].withOpacity(0.95),
                        category['color'].withOpacity(0.35),
                        const Color(0xFF160D2C),
                      ],
                    ),
                    border: Border.all(
                      color: category['color'],
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: category['color'].withOpacity(0.4),
                        blurRadius: 13,
                      ),
                    ],
                  ),
                  child: Icon(
                    category['icon'],
                    color: Colors.white,
                    size: 31,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  category['name'],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // SECTION HEADER

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(17, 7, 17, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const Text(
            'See All  →',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // LIVE NOW GRID

  Widget _liveGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 15),
      itemCount: liveHosts.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.88,
      ),
      itemBuilder: (context, index) {
        final host = liveHosts[index];

        return ClipRRect(
          borderRadius: BorderRadius.circular(17),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                host['image']!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: panel,
                  child: const Icon(
                    Icons.person,
                    color: muted,
                    size: 55,
                  ),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Color(0xCC080512),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 8,
                top: 8,
                child: _pill('● LIVE', liveRed),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: _pill('◉ ${host['views']}', Colors.black87),
              ),
              Positioned(
                left: 10,
                bottom: 10,
                child: Text(
                  host['name']!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Positioned(
                right: 10,
                bottom: 9,
                child: Icon(
                  Icons.verified,
                  color: pink,
                  size: 18,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _pill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  // FEATURE CARDS

  Widget _featureCards() {
    final tiles = [
      {
        'title': 'Recommended\nLive Rooms',
        'icon': Icons.live_tv_outlined,
        'colors': [Color(0xFF08B9F5), Color(0xFF3150D9)],
      },
      {
        'title': 'Trending\nAudio Rooms',
        'icon': Icons.graphic_eq,
        'colors': [Color(0xFFAA16F5), Color(0xFFE900B9)],
      },
      {
        'title': 'Active\nPK Battles',
        'icon': Icons.shield_outlined,
        'colors': [Color(0xFFFF426F), Color(0xFFAD145E)],
      },
      {
        'title': 'Social\nGame Rooms',
        'icon': Icons.sports_esports_outlined,
        'colors': [Color(0xFF00C8E8), Color(0xFF0875CE)],
      },
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(13, 10, 13, 13),
      child: Row(
        children: List.generate(tiles.length, (index) {
          final tile = tiles[index];
          final colors = tile['colors'] as List<Color>;

          return Expanded(
            child: Container(
              height: 112,
              margin: EdgeInsets.only(right: index == 3 ? 0 : 7),
              padding: const EdgeInsets.fromLTRB(8, 10, 6, 7),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colors,
                ),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors.first.withOpacity(0.25),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    tile['icon'] as IconData,
                    color: Colors.white,
                    size: 27,
                  ),
                  const Spacer(),
                  Text(
                    tile['title'] as String,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      height: 1.15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Spacer(),
                  const Align(
                    alignment: Alignment.bottomRight,
                    child: Icon(
                      Icons.chevron_right,
                      color: Colors.white,
                      size: 19,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  // POPULAR AND FOLLOWED HOSTS

  Widget _hostPanels() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _hostPanel(
              'Popular Hosts 👑',
              popularHosts,
              false,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: _hostPanel(
              'Followed Hosts ❤️',
              followedHosts,
              true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _hostPanel(
      String title,
      List<Map<String, String>> hosts,
      bool online,
      ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 9, 8, 10),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF302044)),
      ),
      child: Column(
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: hosts.take(4).map((host) {
              return Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 49,
                      height: 49,
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: online
                              ? [liveRed, purple]
                              : [
                            const Color(0xFFFFD04A),
                            const Color(0xFFFF8A00),
                          ],
                        ),
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          host['image']!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: panel,
                            child: const Icon(
                              Icons.person,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      host['name']!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                      ),
                    ),
                    if (online)
                      Container(
                        margin: const EdgeInsets.only(top: 3),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: liveRed,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Live',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                          ),
                        ),
                      )
                    else
                      const Text(
                        '♥ 412K',
                        style: TextStyle(
                          color: muted,
                          fontSize: 8,
                        ),
                      ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 9),

          // SEE ALL BUTTON
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AllHostsScreen(
                    title: online ? 'Followed Hosts' : 'Popular Hosts',
                    hosts: hosts,
                    showLive: online,
                  ),
                ),
              );
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'See All',
                    style: TextStyle(
                      color: pink,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward,
                    color: pink,
                    size: 13,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // VIDEO LIVE ROOMS

  Widget _videoRooms() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Video Live Rooms 🎬',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _videoTile(
                  'assets/creators/video_host_1.jpg',
                  '5.6K',
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _videoTile(
                  'assets/creators/video_host_2.jpg',
                  '3.9K',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _videoTile(String image, String views) {
    return AspectRatio(
      aspectRatio: 0.85,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              image,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: panel,
                child: const Icon(
                  Icons.videocam,
                  color: muted,
                  size: 40,
                ),
              ),
            ),
            Positioned(
              left: 6,
              top: 7,
              child: _pill('LIVE', liveRed),
            ),
            Positioned(
              right: 5,
              top: 7,
              child: _pill('◉ $views', Colors.black87),
            ),
            const Center(
              child: Icon(
                Icons.play_circle_fill,
                color: Colors.white70,
                size: 38,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // TRENDING AUDIO ROOMS

  Widget _audioRooms() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 17, 15, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Trending Audio Rooms 🎧',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          _audioTile(
            'Music Lovers 🎵',
            '1.3K Listening',
            Icons.mic,
            purple,
          ),
          const SizedBox(height: 8),
          _audioTile(
            'Friendship Chat 💬',
            '892 Listening',
            Icons.groups,
            blue,
          ),
        ],
      ),
    );
  }

  Widget _audioTile(
      String title,
      String count,
      IconData icon,
      Color color,
      ) {
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.55)),
      ),
      child: Row(
        children: [
          Container(
            width: 47,
            height: 47,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.2),
              border: Border.all(color: color),
            ),
            child: Icon(icon, color: color, size: 25),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '🟢 $count',
                  style: const TextStyle(
                    color: muted,
                    fontSize: 9,
                  ),
                ),
                const Text(
                  '👥 👥 👥',
                  style: TextStyle(fontSize: 9),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                colors: [pink, purple],
              ),
            ),
            child: const Text(
              'Join',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // BOTTOM NAVIGATION

  Widget _bottomNavigation() {
    return Container(
      height: 78,
      decoration: BoxDecoration(
        color: const Color(0xFF100A20),
        border: Border.all(color: purple.withOpacity(0.6)),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(27),
        ),
      ),
      child: Row(
        children: [
          _navItem(Icons.home_filled, 'Home', 0),
          _navItem(Icons.explore_outlined, 'Discover', 1),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => selectedTab = 2),
              child: Transform.translate(
                offset: const Offset(0, -9),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 78,
                      height: 53,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        gradient: const LinearGradient(
                          colors: [pink, purple, blue],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: pink.withOpacity(0.45),
                            blurRadius: 15,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.videocam_outlined,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Go Live',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _navItem(Icons.chat_bubble_outline, 'Messages', 3),
          _navItem(
            Icons.person_outline,
            'Profile',
            4,
            onTap: () => Get.toNamed(AppRoutes.login),
          ),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int index, {VoidCallback? onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap ?? () => setState(() => selectedTab = index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: selectedTab == index ? pink : Colors.white,
              size: 25,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: selectedTab == index ? Colors.white : muted,
                fontSize: 10,
                fontWeight: selectedTab == index
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// ALL HOSTS SCREEN
// Used by both Popular Hosts and Followed Hosts.
// =====================================================

class AllHostsScreen extends StatelessWidget {
  final String title;
  final List<Map<String, String>> hosts;
  final bool showLive;

  const AllHostsScreen({
    super.key,
    required this.title,
    required this.hosts,
    required this.showLive,
  });

  static const Color bg = Color(0xFF080512);
  static const Color panel = Color(0xFF171027);
  static const Color pink = Color(0xFFFF16C8);
  static const Color liveRed = Color(0xFFFF0000);
  static const Color muted = Color(0xFFB8AEC8);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.search),
          ),
        ],
      ),
      body: hosts.isEmpty
          ? const Center(
        child: Text(
          'No creators found',
          style: TextStyle(color: Colors.white),
        ),
      )
          : GridView.builder(
        padding: const EdgeInsets.all(15),
        itemCount: hosts.length,
        gridDelegate:
        const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.78,
        ),
        itemBuilder: (context, index) {
          final host = hosts[index];

          return Container(
            decoration: BoxDecoration(
              color: panel,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(
                color: const Color(0xFF38204B),
              ),
            ),
            child: Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(17),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: Image.asset(
                        host['image']!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: panel,
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 55,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    children: [
                      Text(
                        host['name']!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (showLive)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: liveRed,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            '● LIVE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      else
                        const Text(
                          '♥ 412K Followers',
                          style: TextStyle(
                            color: muted,
                            fontSize: 10,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}