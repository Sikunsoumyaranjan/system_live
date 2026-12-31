import 'package:flutter/material.dart';
import 'package:system_live/core/constants/app_colors.dart';
import 'package:system_live/services/chat_api_service.dart';
import 'conversation_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController searchController =
  TextEditingController();

  int selectedFilter = 0;

  bool isLoading = true;
  bool hasError = false;

  String errorMessage = '';

  List<Map<String, dynamic>> conversations = [];

  final List<String> filters = [
    'All',
    'Unread',
    'Groups',
  ];

  @override
  void initState() {
    super.initState();
    loadConversations();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // ==========================================
  // LOAD CONVERSATIONS FROM BACKEND
  // ==========================================

  Future<void> loadConversations() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      hasError = false;
      errorMessage = '';
    });

    try {
      final result =
      await ChatApiService.getConversations();

      if (!mounted) return;

      setState(() {
        conversations = result;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        hasError = true;
        errorMessage = error.toString();
      });

      debugPrint('Chat loading error: $error');
    }
  }

  // ==========================================
  // DATA HELPERS
  // ==========================================

  String contactName(Map<String, dynamic> chat) {
    return (chat['display_name'] ??
        chat['title'] ??
        'SYSTEM LIVE User')
        .toString();
  }

  String lastMessage(Map<String, dynamic> chat) {
    final message = chat['last_message'];

    if (message == null ||
        message.toString().trim().isEmpty) {
      return 'Start a conversation';
    }

    return message.toString();
  }

  int unreadCount(Map<String, dynamic> chat) {
    return int.tryParse(
      (chat['unread_count'] ?? 0).toString(),
    ) ??
        0;
  }

  int conversationId(Map<String, dynamic> chat) {
    return int.tryParse(
      (chat['id'] ?? 0).toString(),
    ) ??
        0;
  }

  bool isGroup(Map<String, dynamic> chat) {
    return chat['conversation_type'] == 'group';
  }

  String formatTime(dynamic value) {
    if (value == null) return '';

    try {
      final date = DateTime.parse(value.toString()).toLocal();
      final now = DateTime.now();

      if (date.year == now.year &&
          date.month == now.month &&
          date.day == now.day) {
        final hour = date.hour % 12 == 0
            ? 12
            : date.hour % 12;

        final minute =
        date.minute.toString().padLeft(2, '0');

        final period = date.hour >= 12 ? 'PM' : 'AM';

        return '$hour:$minute $period';
      }

      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return '';
    }
  }

  // ==========================================
  // FILTER CONVERSATIONS
  // ==========================================

  List<Map<String, dynamic>> get filteredConversations {
    final query =
    searchController.text.trim().toLowerCase();

    return conversations.where((chat) {
      final name = contactName(chat).toLowerCase();
      final message = lastMessage(chat).toLowerCase();

      final matchesSearch =
          name.contains(query) || message.contains(query);

      final matchesFilter = switch (selectedFilter) {
        1 => unreadCount(chat) > 0,
        2 => isGroup(chat),
        _ => true,
      };

      return matchesSearch && matchesFilter;
    }).toList();
  }

  // ==========================================
  // OPEN CONVERSATION
  // ==========================================

  Future<void> openConversation(
      Map<String, dynamic> chat,
      ) async {
    final id = conversationId(chat);

    if (id <= 0) {
      _showMessage('Invalid conversation ID.');
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ConversationScreen(
          conversationId: id,
          name: contactName(chat),
          isGroup: isGroup(chat),
        ),
      ),
    );

    if (mounted) {
      loadConversations();
    }
  }

  // ==========================================
  // MESSAGE
  // ==========================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.purple,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ==========================================
  // MAIN UI
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final items = filteredConversations;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchBar(),
            _buildFilterTabs(),
            Expanded(
              child: _buildConversationBody(items),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // HEADER
  // ==========================================

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        20, 18, 20, 16,
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Messages',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Connect with your friends',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          _headerButton(
            Icons.refresh_rounded,
            loadConversations,
          ),
        ],
      ),
    );
  }

  Widget _headerButton(
      IconData icon,
      VoidCallback onTap,
      ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 43,
        height: 43,
        decoration: BoxDecoration(
          color: AppColors.lightPink,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.border,
          ),
        ),
        child: Icon(
          icon,
          color: AppColors.purple,
          size: 21,
        ),
      ),
    );
  }

  // ==========================================
  // SEARCH
  // ==========================================

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
      ),
      child: Container(
        height: 49,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: AppColors.border,
          ),
        ),
        child: TextField(
          controller: searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search conversations...',
            hintStyle: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: AppColors.purple,
            ),
            suffixIcon: searchController.text.isEmpty
                ? null
                : IconButton(
              onPressed: () {
                searchController.clear();
                setState(() {});
              },
              icon: const Icon(
                Icons.close_rounded,
                color: AppColors.textSecondary,
              ),
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 14,
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // FILTER TABS
  // ==========================================

  Widget _buildFilterTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        20, 20, 20, 12,
      ),
      child: Row(
        children: List.generate(
          filters.length,
              (index) {
            final selected = selectedFilter == index;

            return GestureDetector(
              onTap: () {
                setState(() {
                  selectedFilter = index;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  gradient: selected
                      ? AppColors.brandGradient
                      : null,
                  color: selected
                      ? null
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: selected
                        ? Colors.transparent
                        : AppColors.border,
                  ),
                ),
                child: Text(
                  filters[index],
                  style: TextStyle(
                    color: selected
                        ? Colors.white
                        : AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ==========================================
  // BODY
  // ==========================================

  Widget _buildConversationBody(
      List<Map<String, dynamic>> items,
      ) {
    if (isLoading && conversations.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.purple,
        ),
      );
    }

    if (hasError && conversations.isEmpty) {
      return _buildErrorState();
    }

    if (items.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      color: AppColors.pink,
      onRefresh: loadConversations,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          20, 5, 20, 20,
        ),
        itemCount: items.length,
        separatorBuilder: (_, __) => const Divider(
          color: AppColors.border,
          height: 1,
          indent: 68,
        ),
        itemBuilder: (context, index) {
          return _buildConversationTile(items[index]);
        },
      ),
    );
  }

  // ==========================================
  // CONVERSATION TILE
  // ==========================================

  Widget _buildConversationTile(
      Map<String, dynamic> chat,
      ) {
    final name = contactName(chat);
    final unread = unreadCount(chat);
    final group = isGroup(chat);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => openConversation(chat),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 13,
        ),
        child: Row(
          children: [
            _buildAvatar(
              name,
              isGroup: group,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    lastMessage(chat),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatTime(
                    chat['last_message_time'] ??
                        chat['updated_at'],
                  ),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 8),
                if (unread > 0)
                  Container(
                    constraints: const BoxConstraints(
                      minWidth: 20,
                      minHeight: 20,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                    ),
                    decoration: const BoxDecoration(
                      gradient: AppColors.brandGradient,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      unread > 99 ? '99+' : '$unread',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // AVATAR
  // ==========================================

  Widget _buildAvatar(
      String name, {
        bool isGroup = false,
      }) {
    final initial = name.trim().isEmpty
        ? '?'
        : name.trim()[0].toUpperCase();

    return Container(
      width: 53,
      height: 53,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.brandGradient,
        border: Border.all(
          color: AppColors.border,
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: isGroup
          ? const Icon(
        Icons.groups_rounded,
        color: Colors.white,
        size: 25,
      )
          : Text(
        initial,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 21,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ==========================================
  // EMPTY STATE
  // ==========================================

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.chat_bubble_outline_rounded,
            color: AppColors.purple,
            size: 48,
          ),
          const SizedBox(height: 12),
          Text(
            searchController.text.isNotEmpty
                ? 'No matching conversations'
                : 'No conversations yet',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Your conversations will appear here.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 14),
          TextButton(
            onPressed: loadConversations,
            child: const Text('Refresh'),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // ERROR STATE
  // ==========================================

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: AppColors.purple,
              size: 48,
            ),
            const SizedBox(height: 14),
            const Text(
              'Unable to load conversations',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: loadConversations,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.purple,
                foregroundColor: Colors.white,
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}