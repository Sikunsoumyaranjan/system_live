import 'package:flutter/material.dart';
import 'package:system_live/core/constants/app_colors.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.creators,
  });

  final List<Map<String, dynamic>> creators;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController =
  TextEditingController();

  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _creatorName(Map<String, dynamic> creator) {
    return (creator['name'] ??
        creator['host_name'] ??
        creator['full_name'] ??
        'Creator')
        .toString();
  }

  String _creatorTitle(Map<String, dynamic> creator) {
    return (creator['title'] ??
        'Join the live conversation')
        .toString();
  }

  String _creatorImage(Map<String, dynamic> creator) {
    return (creator['host_image'] ??
        creator['image_url'] ??
        creator['profile_image'] ??
        creator['profileImage'] ??
        creator['avatar'] ??
        creator['image'] ??
        '')
        .toString()
        .trim();
  }

  List<Map<String, dynamic>> get _results {
    if (_query.isEmpty) return [];

    return widget.creators.where((creator) {
      final name = _creatorName(creator).toLowerCase();
      final title = _creatorTitle(creator).toLowerCase();

      return name.contains(_query) || title.contains(_query);
    }).toList();
  }

  Widget _imageFallback() {
    return Container(
      color: AppColors.lightPurple,
      alignment: Alignment.center,
      child: const Icon(
        Icons.person_rounded,
        color: AppColors.purple,
        size: 28,
      ),
    );
  }

  Widget _creatorAvatar(Map<String, dynamic> creator) {
    final source = _creatorImage(creator);

    if (source.startsWith('https://') ||
        source.startsWith('http://')) {
      return Image.network(
        source,
        width: 54,
        height: 54,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _imageFallback(),
      );
    }

    if (source.startsWith('assets/')) {
      return Image.asset(
        source,
        width: 54,
        height: 54,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _imageFallback(),
      );
    }

    return _imageFallback();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _query = '';
    });
  }

  void _selectCreator(Map<String, dynamic> creator) {
    Navigator.pop(context, _creatorName(creator));
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
        ),
        title: const Text(
          'Search Creators',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                18, 12, 18, 18,
              ),
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: AppColors.purple,
                    width: 1.5,
                  ),
                ),
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  onChanged: (value) {
                    setState(() {
                      _query = value.trim().toLowerCase();
                    });
                  },
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search by creator name...',
                    hintStyle: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.purple,
                    ),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                      onPressed: _clearSearch,
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    border: InputBorder.none,
                    contentPadding:
                    const EdgeInsets.symmetric(vertical: 17),
                  ),
                ),
              ),
            ),
            Expanded(
              child: _query.isEmpty
                  ? const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.search_rounded,
                      size: 48,
                      color: AppColors.purple,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Start typing to find creators',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              )
                  : results.isEmpty
                  ? const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.person_search_rounded,
                      size: 46,
                      color: AppColors.purple,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No creators found',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Try another creator name',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              )
                  : ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  18, 0, 18, 20,
                ),
                itemCount: results.length,
                separatorBuilder: (_, __) =>
                const SizedBox(height: 9),
                itemBuilder: (context, index) {
                  final creator = results[index];

                  return InkWell(
                    borderRadius: BorderRadius.circular(15),
                    onTap: () => _selectCreator(creator),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius:
                        BorderRadius.circular(15),
                        border: Border.all(
                          color: AppColors.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 58,
                            height: 58,
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient:
                              AppColors.brandGradient,
                            ),
                            child: ClipOval(
                              child: _creatorAvatar(creator),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _creatorName(creator),
                                  maxLines: 1,
                                  overflow:
                                  TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color:
                                    AppColors.textPrimary,
                                    fontWeight:
                                    FontWeight.w800,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  _creatorTitle(creator),
                                  maxLines: 1,
                                  overflow:
                                  TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color:
                                    AppColors.textSecondary,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 15,
                            color: AppColors.purple,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}