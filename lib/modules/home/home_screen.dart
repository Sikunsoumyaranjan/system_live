import 'dart:async';

import 'package:flutter/material.dart';
import 'package:system_live/modules/go_live/live_viewer_screen.dart';
import 'package:system_live/services/livekit_service.dart';
import 'package:system_live/services/api_services.dart';
import 'package:system_live/core/constants/app_colors.dart';
import 'package:system_live/modules/home/search_screen.dart';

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
  int currentBanner = 0;
  bool isLoading = false;
  String searchQuery = '';

  final PageController bannerController = PageController();
  Timer? bannerTimer;

  final List<String> filters = [
    'All',
    'Following',
    'Audio',
    'Video',
  ];

  final List<String> bannerImages = List.generate(
    6,
        (index) =>
    'assets/creators/banner_${(index + 1).toString().padLeft(2, '0')}.png',
  );

  List<Map<String, dynamic>> _activeRooms = [];
  List<Map<String, dynamic>> get liveCreators =>
      _activeRooms.isNotEmpty ? _activeRooms : _discoveryCreators;

  List<Map<String, dynamic>> _discoveryCreators = [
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
    _startBannerSlider();
  }

  void _startBannerSlider() {
    bannerTimer = Timer.periodic(
      const Duration(seconds: 3),
          (timer) {
        if (!mounted || !bannerController.hasClients) return;

        final nextPage =
            (currentBanner + 1) % bannerImages.length;

        bannerController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 650),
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

  // LOAD HOME DATA FROM BACKEND

  Future<void> loadHomeData() async {
    if (isLoading) return;

    setState(() => isLoading = true);
    await Future.wait([_loadLiveRooms(), _loadDiscovery()]);
    if (mounted) setState(() => isLoading = false);
  }

  Future<void> _loadLiveRooms() async {
    try {
      final rooms = await LiveKitService.activeRooms();
      if (mounted) setState(() => _activeRooms = rooms);
    } catch (error) {
      debugPrint('Could not refresh active live rooms: $error');
    }
  }

  Future<void> _loadDiscovery() async {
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
            _discoveryCreators = rooms;
          });
        }
      }
    } catch (e) {
      debugPrint('Home API Error: $e');
    }
  }

  // CREATOR DATA HELPERS

  String creatorName(Map<String, dynamic> creator) {
    return (creator['name'] ??
        creator['host_name'] ??
        creator['full_name'] ??
        'Creator')
        .toString();
  }

  String creatorImage(Map<String, dynamic> creator) {
    if (creator['has_cover'] == true && creator['room_name'] is String) {
      return LiveKitService.coverUrl(creator['room_name'] as String);
    }
    return (creator['host_image'] ??
        creator['thumbnail_url'] ??
        creator['image_url'] ??
        creator['profile_image'] ??
        creator['profileImage'] ??
        creator['avatar'] ??
        creator['image'] ??
        '')
        .toString()
        .trim();
  }

  String creatorTitle(Map<String, dynamic> creator) {
    return (creator['title'] ?? 'Join the live conversation')
        .toString();
  }

  Future<void> _openViewer(Map<String, dynamic> creator) async {
    final startedAt = creator['started_at'];
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => LiveViewerScreen(
          roomName: creator['room_name'] as String?,
          hostName: creatorName(creator),
          title: creatorTitle(creator),
          cover: creatorImage(creator),
          audioOnly: _creatorType(creator).contains('audio'),
          startedAt: startedAt is int && startedAt > 0
              ? DateTime.fromMillisecondsSinceEpoch(
                  startedAt * 1000,
                  isUtc: true,
                )
              : null,
        ),
      ),
    );
    if (mounted) unawaited(_loadLiveRooms());
  }

  String _creatorType(Map<String, dynamic> creator) =>
      (creator['type'] ?? creator['media_type'] ?? creator['stream_type'] ?? 'video')
          .toString()
          .toLowerCase();

  int viewerCount(Map<String, dynamic> creator) {
    return int.tryParse(
      (creator['viewers'] ??
          creator['viewer_count'] ??
          0)
          .toString(),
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

  // OPEN SEPARATE SEARCH PAGE

  Future<void> _openSearch() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => SearchScreen(
          creators: List<Map<String, dynamic>>.from(liveCreators),
        ),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      searchQuery = result.toLowerCase();
      selectedFilter = 0;
    });
  }

  // FILTERING

  List<Map<String, dynamic>> get filteredCreators {
    return liveCreators.where((creator) {
      final name = creatorName(creator).toLowerCase();
      final title = creatorTitle(creator).toLowerCase();

      if (!name.contains(searchQuery) &&
          !title.contains(searchQuery)) {
        return false;
      }

      final type = _creatorType(creator);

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

  // IMAGE FALLBACK

  Widget imageFallback() {
    return Container(
      color: AppColors.lightPurple,
      alignment: Alignment.center,
      child: const Icon(
        Icons.person_rounded,
        size: 42,
        color: AppColors.purple,
      ),
    );
  }

  // IMAGE LOADER

  Widget creatorImageWidget(
      String source, {
        double? width,
        double? height,
      }) {
    if (source.isEmpty) {
      return SizedBox(
        width: width,
        height: height,
        child: imageFallback(),
      );
    }

    if (source.startsWith('https://') ||
        source.startsWith('http://')) {
      return Image.network(
        source,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, error, stackTrace) {
          debugPrint('Creator image loading failed: $source');
          return imageFallback();
        },
      );
    }

    if (source.startsWith('assets/')) {
      return Image.asset(
        source,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, error, stackTrace) =>
            imageFallback(),
      );
    }

    debugPrint(
      'Creator image path is not an absolute URL: $source',
    );

    return SizedBox(
      width: width,
      height: height,
      child: imageFallback(),
    );
  }

  // MAIN SCREEN

  @override
  Widget build(BuildContext context) {
    final creators = filteredCreators;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: _header(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 9, 12),
              child: _filterBar(),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.pink,
                onRefresh: loadHomeData,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        16, 10, 16, 24,
                      ),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          _featuredBanner(),
                          const SizedBox(height: 26),
                          _sectionHeader(
                            'Trending Live',
                            '${creators.length} ${_activeRooms.isEmpty ? 'previews' : 'live'}',
                          ),
                          const SizedBox(height: 14),
                          _creatorStories(),
                          const SizedBox(height: 24),
                          _sectionHeader(
                            'Live Now',
                            'See All',
                          ),
                          const SizedBox(height: 16),
                        ]),
                      ),
                    ),
                    if (creators.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _emptyState(),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          16, 0, 16, 24,
                        ),
                        sliver: SliverGrid(
                          delegate: SliverChildBuilderDelegate(
                                (context, index) =>
                                _creatorCard(creators[index]),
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
          ],
        ),
      ),
    );
  }

  // EMPTY STATE

  Widget _emptyState() {
    return Center(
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
                searchQuery = '';
              });
            },
            child: const Text('Show All'),
          ),
        ],
      ),
    );
  }

  // HEADER

  Widget _header() {
    return Row(
      children: [
        Image.asset(
          'assets/creators/system_live_logo.png',
          width: 43,
          height: 43,
          fit: BoxFit.contain,
          errorBuilder: (_, error, stackTrace) =>
          const Icon(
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
        _headerButton(Icons.search_rounded, _openSearch),
        const SizedBox(width: 8),
        _headerButton(
          Icons.notifications_none_rounded,
          _openNotifications,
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

  Widget _headerButton(
      IconData icon,
      VoidCallback onTap,
      ) {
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

  void _openNotifications() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (context) => const SafeArea(
        child: ListTile(
          leading: Icon(
            Icons.notifications_none_rounded,
            color: AppColors.purple,
          ),
          title: Text(
            'Notifications',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text('No notifications yet'),
        ),
      ),
    );
  }

  // FILTER BAR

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
                gradient:
                selected ? AppColors.brandGradient : null,
                color: selected ? null : AppColors.surface,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: selected
                      ? Colors.transparent
                      : AppColors.border,
                ),
              ),
              child: Center(
                child: Text(
                  filters[index],
                  style: TextStyle(
                    color: selected
                        ? Colors.white
                        : AppColors.textSecondary,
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

  // AUTOMATIC BANNERS

  Widget _featuredBanner() {
    return Column(
      children: [
        SizedBox(
          height: 165,
          width: double.infinity,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: PageView.builder(
              controller: bannerController,
              itemCount: bannerImages.length,
              onPageChanged: (index) {
                setState(() => currentBanner = index);
              },
              itemBuilder: (context, index) {
                return Image.asset(
                  bannerImages[index],
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, error, stackTrace) {
                    return Container(
                      decoration: BoxDecoration(
                        gradient: AppColors.bannerGradient,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.image_not_supported_outlined,
                        color: Colors.white,
                        size: 38,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(bannerImages.length, (index) {
            final selected = currentBanner == index;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: selected ? 20 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.purple
                    : AppColors.border,
                borderRadius: BorderRadius.circular(10),
              ),
            );
          }),
        ),
      ],
    );
  }

  // SECTION HEADER

  Widget _sectionHeader(
      String title,
      String trailing,
      ) {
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

  // CREATOR STORIES

  Widget _creatorStories() {
    return SizedBox(
      height: 91,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: liveCreators.length,
        itemBuilder: (context, index) {
          final creator = liveCreators[index];

          return GestureDetector(
            onTap: () => _openViewer(creator),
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
                      child: creatorImageWidget(
                        creatorImage(creator),
                      ),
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

  // DISCOVER LIVE CARDS

  Widget _creatorCard(Map<String, dynamic> creator) {
    final image = creatorImage(creator);
    final name = creatorName(creator);
    final viewers = viewerCount(creator);
    final title = creatorTitle(creator);
    final isPreview = creator['room_name'] == null;

    return GestureDetector(
      onTap: () => _openViewer(creator),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.purple.withValues(alpha: 0.07),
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
                      child: Row(
                        children: [
                          const Icon(
                            Icons.circle,
                            size: 6,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isPreview ? 'PREVIEW' : 'LIVE',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!isPreview) Positioned(
                    right: 9,
                    top: 9,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.48),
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
}