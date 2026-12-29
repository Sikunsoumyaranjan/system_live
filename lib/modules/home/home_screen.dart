import 'package:flutter/material.dart';
import 'package:system_live/app/theme/app_theme.dart';
import 'package:system_live/services/api_services.dart';
import 'package:system_live/core/constants/app_colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onOpenProfile,
  });

  final VoidCallback onOpenProfile;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedFilter = 0;
  bool isLoading = false;
  String searchQuery = '';

  final TextEditingController searchController = TextEditingController();

  final List<String> filters = [
    'All',
    'Following',
    'Audio',
    'Video',
  ];

  List<Map<String, dynamic>> liveCreators = [
    {
      'name': 'Riya Sharma',
      'image': 'assets/creators/creator_04.jpg',
      'title': 'Lets talk and have fun ❤️',
      'viewers': 12400,
      'type': 'video',
      'is_following': true,
    },
    {
      'name': 'Neha Singh',
      'image': 'assets/creators/creator_07.jpg',
      'title': 'Bollywood music night 🎵',
      'viewers': 8900,
      'type': 'audio',
      'is_following': true,
    },
    {
      'name': 'Pooja Das',
      'image': 'assets/creators/creator_02.jpg',
      'title': 'Welcome to my live',
      'viewers': 6700,
      'type': 'video',
      'is_following': false,
    },
    {
      'name': 'Sara Khan',
      'image': 'assets/creators/creator_06.jpg',
      'title': 'Music and conversations',
      'viewers': 5100,
      'type': 'audio',
      'is_following': false,
    },
    {
      'name': 'Kirti Patel',
      'image': 'assets/creators/creator_09.jpg',
      'title': 'Come join my live',
      'viewers': 4300,
      'type': 'video',
      'is_following': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    loadHomeData();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadHomeData() async {
    if (isLoading) return;

    setState(() => isLoading = true);

    try {
      final response = await ApiService.getHome();
      final data = response['data'];

      if (data is Map && data['liveRooms'] is List) {
        final rooms = (data['liveRooms'] as List)
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();

        if (mounted && rooms.isNotEmpty) {
          setState(() {
            liveCreators = rooms;
          });
        }
      }
    } catch (_) {
      // Keep demo creators visible if the server is unavailable.
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  List<Map<String, dynamic>> get filteredCreators {
    return liveCreators.where((creator) {
      final name = (creator['name'] ??
          creator['host_name'] ??
          creator['full_name'] ??
          '')
          .toString()
          .toLowerCase();

      final title = (creator['title'] ?? '').toString().toLowerCase();

      if (!name.contains(searchQuery) && !title.contains(searchQuery)) {
        return false;
      }

      final type = (creator['type'] ??
          creator['media_type'] ??
          creator['stream_type'] ??
          'video')
          .toString()
          .toLowerCase();

      if (selectedFilter == 1) {
        return creator['is_following'] == true;
      }

      if (selectedFilter == 2) {
        return type.contains('audio');
      }

      if (selectedFilter == 3) {
        return type.contains('video');
      }

      return true;
    }).toList();
  }

  String creatorName(Map<String, dynamic> creator) {
    return (creator['name'] ??
        creator['host_name'] ??
        creator['full_name'] ??
        'Creator')
        .toString();
  }

  String creatorImage(Map<String, dynamic> creator) {
    return (creator['image_url'] ??
        creator['profile_image'] ??
        creator['image'] ??
        '')
        .toString();
  }

  int viewerCount(Map<String, dynamic> creator) {
    return int.tryParse(
      (creator['viewers'] ?? creator['viewer_count'] ?? 0).toString(),
    ) ??
        0;
  }

  String compactCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    }

    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }

    return count.toString();
  }

  Widget creatorImageWidget(
      String source, {
        double? width,
        double? height,
      }) {
    if (source.startsWith('http://') || source.startsWith('https://')) {
      return Image.network(
        source,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => imageFallback(),
      );
    }

    if (source.startsWith('assets/')) {
      return Image.asset(
        source,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => imageFallback(),
      );
    }

    return imageFallback();
  }

  Widget imageFallback() {
    return Container(
      color: AppColors.lightPurple,
      child: const Center(
        child: Icon(
          Icons.person_rounded,
          size: 42,
          color: AppColors.purple,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final creators = filteredCreators;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.pink,
          onRefresh: loadHomeData,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _header(),
                    const SizedBox(height: 20),
                    _searchBar(),
                    const SizedBox(height: 20),
                    _filterBar(),
                    const SizedBox(height: 20),
                    _featuredBanner(),
                    const SizedBox(height: 24),
                    _sectionHeader(
                      'Live Creators',
                      '${creators.length} Live',
                    ),
                    const SizedBox(height: 14),
                    _creatorStories(),
                    const SizedBox(height: 22),
                    _sectionHeader('Discover Live', 'See All'),
                    const SizedBox(height: 14),
                  ]),
                ),
              ),
              if (isLoading && liveCreators.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.purple,
                    ),
                  ),
                )
              else if (creators.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.sensors_off_rounded,
                          size: 48,
                          color: AppColors.purple,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'No live creators found',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              selectedFilter = 0;
                              searchController.clear();
                              searchQuery = '';
                            });
                          },
                          child: const Text('Show All'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                          (context, index) {
                        return _creatorCard(creators[index]);
                      },
                      childCount: creators.length,
                    ),
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.72,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Image.asset(
          'assets/creators/system_live_logo.png',
          width: 43,
          height: 43,
          errorBuilder: (context, error, stackTrace) => const Icon(
            Icons.play_circle_fill_rounded,
            size: 40,
            color: AppColors.purple,
          ),
        ),
        const SizedBox(width: 8),
        const Expanded(
          child: Text(
            'SYSTEM LIVE',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 19,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
        ),
        _headerButton(
          Icons.account_balance_wallet_outlined,
              () => _showDemoMessage('Open Wallet from the bottom navigation.'),
        ),
        const SizedBox(width: 8),
        _headerButton(
          Icons.notifications_none_rounded,
              () => _showDemoMessage('You are all caught up!'),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: widget.onOpenProfile,
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.lightPurple,
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: AppColors.purple,
            ),
          ),
        ),
      ],
    );
  }

  Widget _headerButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.lightPink,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Icon(
          icon,
          color: AppColors.purple,
          size: 21,
        ),
      ),
    );
  }

  Widget _searchBar() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: TextField(
        controller: searchController,
        onChanged: (value) {
          setState(() {
            searchQuery = value.trim().toLowerCase();
          });
        },
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 13,
        ),
        decoration: const InputDecoration(
          hintText: 'Search creators and live streams',
          hintStyle: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: AppColors.purple,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _filterBar() {
    return Row(
      children: List.generate(filters.length, (index) {
        final selected = selectedFilter == index;

        return Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() => selectedFilter = index);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 7),
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: BoxDecoration(
                gradient: selected ? AppColors.brandGradient : null,
                color: selected ? null : AppColors.surface,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: selected ? Colors.transparent : AppColors.border,
                ),
              ),
              child: Center(
                child: Text(
                  filters[index],
                  style: TextStyle(
                    color: selected ? Colors.white : AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _featuredBanner() {
    return Container(
      height: 165,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: AppColors.bannerGradient,
        boxShadow: [
          BoxShadow(
            color: AppColors.purple.withOpacity(0.16),
            blurRadius: 15,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -15,
            top: -20,
            child: Icon(
              Icons.graphic_eq_rounded,
              size: 180,
              color: Colors.white.withOpacity(0.10),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.20),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'SYSTEM LIVE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Your Moment.\nYour Live Stage.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    height: 1.15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Connect with creators around you',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const Positioned(
            right: 22,
            bottom: 20,
            child: Icon(
              Icons.play_circle_fill_rounded,
              color: Colors.white,
              size: 54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, String trailing) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Text(
          trailing,
          style: const TextStyle(
            color: AppColors.purple,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _creatorStories() {
    return SizedBox(
      height: 91,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: liveCreators.length,
        itemBuilder: (context, index) {
          final creator = liveCreators[index];

          return GestureDetector(
            onTap: () => _openCreator(creator),
            child: SizedBox(
              width: 75,
              child: Column(
                children: [
                  Container(
                    width: 57,
                    height: 57,
                    padding: const EdgeInsets.all(2.5),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.brandGradient,
                    ),
                    child: ClipOval(
                      child: creatorImageWidget(creatorImage(creator)),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    creatorName(creator),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _creatorCard(Map<String, dynamic> creator) {
    final image = creatorImage(creator);
    final name = creatorName(creator);
    final viewers = viewerCount(creator);
    final title =
    (creator['title'] ?? 'Join the live conversation').toString();

    return GestureDetector(
      onTap: () => _openCreator(creator),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.purple.withOpacity(0.07),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(17),
                    ),
                    child: creatorImageWidget(image),
                  ),
                  Positioned(
                    top: 9,
                    left: 9,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.circle,
                            size: 6,
                            color: Colors.white,
                          ),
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
                    ),
                  ),
                  Positioned(
                    right: 9,
                    top: 9,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.48),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.visibility_rounded,
                            color: Colors.white,
                            size: 11,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            compactCount(viewers),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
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
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10,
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

  void _openCreator(Map<String, dynamic> creator) {
    final name = creatorName(creator);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening $name live stream'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _showDemoMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}