import 'package:flutter/material.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const Color bg = Color(0xFF070619);
  static const Color surface = Color(0xFF17132F);
  static const Color pink = Color(0xFFFF27C8);
  static const Color purple = Color(0xFF9B25FF);
  static const Color blue = Color(0xFF00CFFF);
  static const Color muted = Color(0xFFAAA6C5);

  // Content tabs and bottom navigation have separate indexes.
  int selectedTab = 0;
  int selectedCategory = 0;
  final int selectedNavIndex = 1;

  final TextEditingController searchController = TextEditingController();

  final List<String> tabs = [
    'Live Streams',
    'Creators',
    'Videos',
  ];

  final List<String> categories = [
    'For You',
    'Music',
    'Dance',
    'Gaming',
    'Chat',
    'Comedy',
    'Lifestyle',
  ];

  final List<String> hashtags = [
    '#Trending',
    '#Music',
    '#Dance',
    '#IndianCreators',
    '#LiveFun',
    '#Gaming',
  ];

  final List<Map<String, dynamic>> creators = [
    {
      'name': 'Pooja',
      'username': '@pooja_live',
      'image': 'assets/creators/host_pooja.jpg',
      'followers': '25.6K',
      'live': true,
    },
    {
      'name': 'Riya',
      'username': '@riya_official',
      'image': 'assets/creators/host_riya.jpg',
      'followers': '18.2K',
      'live': true,
    },
    {
      'name': 'Aisha',
      'username': '@aisha_star',
      'image': 'assets/creators/host_aisha.jpg',
      'followers': '42.1K',
      'live': false,
    },
    {
      'name': 'Neha',
      'username': '@neha_vibes',
      'image': 'assets/creators/host_neha.jpg',
      'followers': '12.8K',
      'live': true,
    },
  ];

  final List<Map<String, dynamic>> liveStreams = [
    {
      'name': 'Pooja Sharma',
      'title': 'Come and enjoy with me ❤️',
      'image': 'assets/creators/host_pooja.jpg',
      'viewers': '2.4K',
      'category': 'Music',
    },
    {
      'name': 'Riya Das',
      'title': 'Bollywood songs and fun 🎵',
      'image': 'assets/creators/host_riya.jpg',
      'viewers': '1.8K',
      'category': 'Music',
    },
    {
      'name': 'Aisha Khan',
      'title': 'Lets talk together 💜',
      'image': 'assets/creators/host_aisha.jpg',
      'viewers': '980',
      'category': 'Chat',
    },
    {
      'name': 'Neha Patel',
      'title': 'Dance time 🔥',
      'image': 'assets/creators/host_neha.jpg',
      'viewers': '3.1K',
      'category': 'Dance',
    },
  ];

  final List<Map<String, dynamic>> videos = [
    {
      'title': 'Beautiful evening vibes',
      'creator': 'Pooja',
      'image': 'assets/creators/host_pooja.jpg',
      'views': '12.5K',
    },
    {
      'title': 'Dance challenge 🔥',
      'creator': 'Riya',
      'image': 'assets/creators/host_riya.jpg',
      'views': '8.2K',
    },
    {
      'title': 'Music and happiness',
      'creator': 'Aisha',
      'image': 'assets/creators/host_aisha.jpg',
      'views': '21K',
    },
    {
      'title': 'My daily lifestyle',
      'creator': 'Neha',
      'image': 'assets/creators/host_neha.jpg',
      'views': '6.7K',
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // ==========================================
  // PAGE NAVIGATION
  // ==========================================

  void _openPage(String route) {
    if (route == '/explore') return;
    Navigator.pushReplacementNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(child: _buildSearchBar()),
            SliverToBoxAdapter(child: _buildCategories()),
            SliverToBoxAdapter(child: _buildTrendingHashtags()),
            SliverToBoxAdapter(child: _buildTabs()),
            SliverToBoxAdapter(child: _buildSelectedContent()),
            const SliverToBoxAdapter(
              child: SizedBox(height: 25),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _bottomNavigation(),
    );
  }

  // ==========================================
  // HEADER
  // ==========================================

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Explore',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Discover creators and trending content',
                  style: TextStyle(color: muted, fontSize: 12),
                ),
              ],
            ),
          ),
          _iconButton(Icons.notifications_none_rounded, () {}),
          const SizedBox(width: 10),
          _iconButton(Icons.tune_rounded, _showFilterOptions),
        ],
      ),
    );
  }

  Widget _iconButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        height: 45,
        width: 45,
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Icon(icon, color: Colors.white, size: 21),
      ),
    );
  }

  // ==========================================
  // SEARCH
  // ==========================================

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: purple.withOpacity(0.25)),
        ),
        child: TextField(
          controller: searchController,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          cursorColor: pink,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: 'Search creators, videos, hashtags...',
            hintStyle: const TextStyle(color: muted, fontSize: 12),
            prefixIcon: const Icon(Icons.search_rounded, color: pink),
            suffixIcon: IconButton(
              icon: const Icon(Icons.close_rounded, color: muted),
              onPressed: () {
                searchController.clear();
                setState(() {});
              },
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 17),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // CATEGORIES
  // ==========================================

  Widget _buildCategories() {
    return SizedBox(
      height: 65,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final selected = selectedCategory == index;

          return GestureDetector(
            onTap: () => setState(() => selectedCategory = index),
            child: Container(
              margin: const EdgeInsets.only(right: 9),
              padding: const EdgeInsets.symmetric(
                horizontal: 17,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                gradient: selected
                    ? const LinearGradient(colors: [purple, pink])
                    : null,
                color: selected ? null : surface,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: selected
                      ? Colors.transparent
                      : Colors.white.withOpacity(0.07),
                ),
              ),
              child: Center(
                child: Text(
                  categories[index],
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight:
                    selected ? FontWeight.bold : FontWeight.w500,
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
  // TRENDING HASHTAGS
  // ==========================================

  Widget _buildTrendingHashtags() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 15, 18, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeading('Trending Hashtags', 'Explore popular topics'),
          const SizedBox(height: 13),
          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: hashtags.map((tag) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: purple.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: purple.withOpacity(0.35)),
                ),
                child: Text(
                  tag,
                  style: const TextStyle(
                    color: Color(0xFFD8B5FF),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // CONTENT TABS
  // ==========================================

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 5, 18, 18),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: List.generate(tabs.length, (index) {
            final selected = selectedTab == index;

            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => selectedTab = index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    gradient: selected
                        ? const LinearGradient(colors: [purple, pink])
                        : null,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Center(
                    child: Text(
                      tabs[index],
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight:
                        selected ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildSelectedContent() {
    switch (selectedTab) {
      case 1:
        return _buildCreatorsSection();
      case 2:
        return _buildVideosSection();
      default:
        return _buildLiveSection();
    }
  }

  // ==========================================
  // LIVE STREAMS
  // ==========================================

  Widget _buildLiveSection() {
    final query = searchController.text.toLowerCase();

    final filtered = liveStreams.where((item) {
      final matchesSearch =
          item['name'].toString().toLowerCase().contains(query) ||
              item['title'].toString().toLowerCase().contains(query);

      final category = categories[selectedCategory];
      final matchesCategory = category == 'For You' ||
          item['category'].toString().toLowerCase() ==
              category.toLowerCase();

      return matchesSearch && matchesCategory;
    }).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        children: [
          _sectionHeading('Live Now', '${filtered.length} streams'),
          const SizedBox(height: 15),
          if (filtered.isEmpty)
            _emptyState('No live streams found')
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filtered.length,
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 13,
                mainAxisSpacing: 14,
                childAspectRatio: 0.72,
              ),
              itemBuilder: (context, index) =>
                  _liveCard(filtered[index]),
            ),
        ],
      ),
    );
  }

  Widget _liveCard(Map<String, dynamic> item) {
    return GestureDetector(
      onTap: () => _showMessage(
        'Live room integration will be connected here.',
      ),
      child: Container(
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _assetImage(item['image']),
                  Positioned(top: 10, left: 10, child: _liveBadge()),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.55),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.visibility,
                            color: Colors.white,
                            size: 12,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            item['viewers'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 10,
                    left: 10,
                    right: 10,
                    child: Text(
                      item['title'],
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(color: Colors.black, blurRadius: 8),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      item['name'],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const Icon(Icons.verified, color: blue, size: 15),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // CREATORS
  // ==========================================

  Widget _buildCreatorsSection() {
    final query = searchController.text.toLowerCase();

    final filtered = creators.where((creator) {
      return creator['name'].toString().toLowerCase().contains(query) ||
          creator['username'].toString().toLowerCase().contains(query);
    }).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        children: [
          _sectionHeading(
            'Recommended Creators',
            '${filtered.length} creators',
          ),
          const SizedBox(height: 14),
          if (filtered.isEmpty)
            _emptyState('No creators found')
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) =>
                  _creatorCard(filtered[index]),
            ),
        ],
      ),
    );
  }

  Widget _creatorCard(Map<String, dynamic> creator) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [pink, purple, blue]),
                ),
                child: CircleAvatar(
                  radius: 28,
                  backgroundColor: surface,
                  backgroundImage: AssetImage(creator['image']),
                ),
              ),
              if (creator['live'] == true)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    height: 13,
                    width: 13,
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                      border: Border.all(color: surface, width: 2),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  creator['name'],
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  creator['username'],
                  style: const TextStyle(color: muted, fontSize: 11),
                ),
                const SizedBox(height: 5),
                Text(
                  '${creator['followers']} followers',
                  style: const TextStyle(color: muted, fontSize: 10),
                ),
              ],
            ),
          ),
          if (creator['live'] == true) ...[
            _liveBadge(),
            const SizedBox(width: 8),
          ],
          SizedBox(
            height: 34,
            child: ElevatedButton(
              onPressed: () =>
                  _showMessage('Follow feature will be connected here.'),
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Follow',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // VIDEOS
  // ==========================================

  Widget _buildVideosSection() {
    final query = searchController.text.toLowerCase();

    final filtered = videos.where((video) {
      return video['title'].toString().toLowerCase().contains(query) ||
          video['creator'].toString().toLowerCase().contains(query);
    }).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        children: [
          _sectionHeading('Trending Videos', '${filtered.length} videos'),
          const SizedBox(height: 15),
          if (filtered.isEmpty)
            _emptyState('No videos found')
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filtered.length,
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 13,
                mainAxisSpacing: 14,
                childAspectRatio: 0.76,
              ),
              itemBuilder: (context, index) =>
                  _videoCard(filtered[index]),
            ),
        ],
      ),
    );
  }

  Widget _videoCard(Map<String, dynamic> video) {
    return GestureDetector(
      onTap: () => _showMessage(
        'Video player integration will be connected here.',
      ),
      child: Container(
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(17),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _assetImage(video['image']),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.55),
                        ],
                      ),
                    ),
                  ),
                  const Center(
                    child: Icon(
                      Icons.play_circle_fill_rounded,
                      color: Colors.white,
                      size: 43,
                    ),
                  ),
                  Positioned(
                    bottom: 9,
                    right: 9,
                    child: Text(
                      '${video['views']} views',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video['title'],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'By ${video['creator']}',
                    style: const TextStyle(color: muted, fontSize: 10),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // COMMON WIDGETS
  // ==========================================

  Widget _assetImage(String path) {
    return Image.asset(
      path,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: const Color(0xFF292044),
          child: const Center(
            child: Icon(Icons.person, color: muted, size: 45),
          ),
        );
      },
    );
  }

  Widget _sectionHeading(String title, String subtitle) {
    return Row(
      children: [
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
        Text(
          subtitle,
          style: const TextStyle(color: muted, fontSize: 10),
        ),
      ],
    );
  }

  Widget _liveBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.redAccent,
        borderRadius: BorderRadius.circular(7),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, color: Colors.white, size: 6),
          SizedBox(width: 4),
          Text(
            'LIVE',
            style: TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 45),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.search_off_rounded, color: muted, size: 40),
            const SizedBox(height: 10),
            Text(
              message,
              style: const TextStyle(color: muted, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // FILTER OPTIONS
  // ==========================================

  void _showFilterOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Explore Filters',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Choose a category from the category bar to filter content.',
                style: TextStyle(color: muted, fontSize: 13),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() => selectedCategory = 0);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purple,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Reset Filters'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: purple,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ==========================================
  // SYSTEM LIVE BOTTOM NAVIGATION
  // ==========================================

  Widget _bottomNavigation() {
    return SafeArea(
      top: false,
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: const Color(0xFF100B24),
          border: Border(
            top: BorderSide(color: purple.withOpacity(.35)),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(
              Icons.home_rounded,
              'Home',
              0,
              '/home',
            ),
            _navItem(
              Icons.explore_rounded,
              'Explore',
              1,
              '/explore',
            ),

            // Raised central Go Live button
            GestureDetector(
              onTap: () => _openPage('/go-live'),
              child: Transform.translate(
                offset: const Offset(0, -9),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [pink, purple, blue],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: pink.withOpacity(.45),
                            blurRadius: 15,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.videocam_rounded,
                        color: Colors.white,
                        size: 27,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Go Live',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            _navItem(
              Icons.account_balance_wallet_rounded,
              'Wallet',
              3,
              '/wallet',
            ),
            _navItem(
              Icons.person_rounded,
              'Profile',
              4,
              '/profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _navItem(
      IconData icon,
      String label,
      int index,
      String route,
      ) {
    final selected = selectedNavIndex == index;

    return GestureDetector(
      onTap: () => _openPage(route),
      child: SizedBox(
        width: 62,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 21,
              color: selected ? pink : muted,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9,
                color: selected ? pink : muted,
                fontWeight:
                selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}