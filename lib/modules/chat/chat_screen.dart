import 'package:flutter/material.dart';
import 'package:system_live/app/theme/app_theme.dart';

import '../../core/constants/app_colors.dart';
import 'conversation_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController searchController = TextEditingController();

  int selectedFilter = 0;

  final List<String> filters = ['All', 'Unread', 'Groups'];

  final List<_ChatContact> contacts = [
    _ChatContact(
      name: 'Priya Sharma',
      message: 'Hey! How are you? 😊',
      time: '2 min',
      avatar: 'P',
      unread: 3,
      online: true,
    ),
    _ChatContact(
      name: 'Rahul Kumar',
      message: 'Thanks for joining my live!',
      time: '15 min',
      avatar: 'R',
      unread: 1,
      online: true,
    ),
    _ChatContact(
      name: 'Ananya Das',
      message: 'That was an amazing stream ❤️',
      time: '1 hr',
      avatar: 'A',
      unread: 0,
      online: true,
    ),
    _ChatContact(
      name: 'SYSTEM LIVE Family',
      message: 'Rohit: Welcome everyone!',
      time: '2 hr',
      avatar: 'S',
      unread: 5,
      online: false,
      isGroup: true,
    ),
    _ChatContact(
      name: 'Sneha Patel',
      message: 'Send me the gift details.',
      time: 'Yesterday',
      avatar: 'S',
      unread: 0,
      online: false,
    ),
    _ChatContact(
      name: 'Amit Singh',
      message: 'See you tomorrow!',
      time: 'Yesterday',
      avatar: 'A',
      unread: 0,
      online: false,
    ),
  ];

  final List<_ChatContact> onlineContacts = [
    _ChatContact(
      name: 'Priya',
      message: '',
      time: '',
      avatar: 'P',
      unread: 0,
      online: true,
    ),
    _ChatContact(
      name: 'Rahul',
      message: '',
      time: '',
      avatar: 'R',
      unread: 0,
      online: true,
    ),
    _ChatContact(
      name: 'Ananya',
      message: '',
      time: '',
      avatar: 'A',
      unread: 0,
      online: true,
    ),
    _ChatContact(
      name: 'Sneha',
      message: '',
      time: '',
      avatar: 'S',
      unread: 0,
      online: true,
    ),
    _ChatContact(
      name: 'Amit',
      message: '',
      time: '',
      avatar: 'A',
      unread: 0,
      online: true,
    ),
  ];

  List<_ChatContact> get filteredContacts {
    final query = searchController.text.toLowerCase().trim();

    return contacts.where((contact) {
      final matchesSearch = contact.name.toLowerCase().contains(query);

      final matchesFilter = switch (selectedFilter) {
        1 => contact.unread > 0,
        2 => contact.isGroup,
        _ => true,
      };

      return matchesSearch && matchesFilter;
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void openConversation(_ChatContact contact) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ConversationScreen(
          name: contact.name,
          avatar: contact.avatar,
          isGroup: contact.isGroup,
        ),
      ),
    );
  }

  void showDemoMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.purple,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchBar(),
            _buildOnlineSection(),
            _buildFilterTabs(),
            Expanded(child: _buildConversationList()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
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
                    fontWeight: FontWeight.w800,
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
            Icons.edit_square,
                () => showDemoMessage('New chat will be available soon.'),
          ),
          const SizedBox(width: 10),
          _headerButton(
            Icons.group_add_outlined,
                () => showDemoMessage('Create group will be available soon.'),
          ),
        ],
      ),
    );
  }

  Widget _headerButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 43,
        height: 43,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(
          icon,
          color: AppColors.purple,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 49,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: AppColors.border),
        ),
        child: TextField(
          controller: searchController,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 14,
          ),
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: 'Search conversations...',
            hintStyle: TextStyle(
              color: AppColors.muted,
              fontSize: 13,
            ),
            prefixIcon: Icon(
              Icons.search_rounded,
              color: AppColors.pink,
            ),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }

  Widget _buildOnlineSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
          child: Row(
            children: [
              const Text(
                'Online Friends',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.lightPink,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${onlineContacts.length} online',
                  style: const TextStyle(
                    color: AppColors.pink,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 91,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 15),
            itemCount: onlineContacts.length,
            itemBuilder: (context, index) {
              final contact = onlineContacts[index];

              return GestureDetector(
                onTap: () => openConversation(contact),
                child: SizedBox(
                  width: 72,
                  child: Column(
                    children: [
                      _buildAvatar(
                        contact.avatar,
                        size: 53,
                        online: true,
                      ),
                      const SizedBox(height: 7),
                      Text(
                        contact.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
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

  Widget _buildFilterTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        children: List.generate(filters.length, (index) {
          final selected = selectedFilter == index;

          return GestureDetector(
            onTap: () {
              setState(() => selectedFilter = index);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                gradient: selected ? AppColors.brandGradient : null,
                color: selected ? null : AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: selected
                    ? null
                    : Border.all(color: AppColors.border),
              ),
              child: Text(
                filters[index],
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight:
                  selected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildConversationList() {
    final items = filteredContacts;

    if (items.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.chat_bubble_outline_rounded,
              color: AppColors.muted,
              size: 42,
            ),
            SizedBox(height: 12),
            Text(
              'No conversations found',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 5, 20, 20),
      itemCount: items.length,
      separatorBuilder: (_, __) => const Divider(
        color: AppColors.border,
        height: 1,
        indent: 75,
      ),
      itemBuilder: (context, index) {
        return _buildConversationTile(items[index]);
      },
    );
  }

  Widget _buildConversationTile(_ChatContact contact) {
    return InkWell(
      onTap: () => openConversation(contact),
      borderRadius: BorderRadius.circular(15),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          children: [
            _buildAvatar(
              contact.avatar,
              size: 53,
              online: contact.online,
              isGroup: contact.isGroup,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contact.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    contact.message,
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
                  contact.time,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 8),
                if (contact.unread > 0)
                  Container(
                    constraints: const BoxConstraints(
                      minWidth: 20,
                      minHeight: 20,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: const BoxDecoration(
                      gradient: AppColors.brandGradient,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${contact.unread}',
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

  Widget _buildAvatar(
      String letter, {
        double size = 50,
        bool online = false,
        bool isGroup = false,
      }) {
    return Stack(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [
                AppColors.pink,
                AppColors.purple,
                AppColors.blue,
              ],
            ),
            border: Border.all(
              color: AppColors.lightPurple,
              width: 2,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            letter,
            style: TextStyle(
              color: Colors.white,
              fontSize: size * 0.38,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        if (online && !isGroup)
          Positioned(
            right: 1,
            bottom: 1,
            child: Container(
              width: 13,
              height: 13,
              decoration: BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.background,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ChatContact {
  final String name;
  final String message;
  final String time;
  final String avatar;
  final int unread;
  final bool online;
  final bool isGroup;

  const _ChatContact({
    required this.name,
    required this.message,
    required this.time,
    required this.avatar,
    required this.unread,
    required this.online,
    this.isGroup = false,
  });
}