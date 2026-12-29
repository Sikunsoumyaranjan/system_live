import 'package:flutter/material.dart';
import 'package:system_live/app/theme/app_theme.dart';

class ConversationScreen extends StatefulWidget {
  final String name;
  final String avatar;
  final bool isGroup;

  const ConversationScreen({
    super.key,
    required this.name,
    required this.avatar,
    this.isGroup = false,
  });

  @override
  State<ConversationScreen> createState() =>
      _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final TextEditingController messageController =
  TextEditingController();

  final ScrollController scrollController = ScrollController();

  final List<_Message> messages = [
    _Message(text: 'Hey! 👋', isMe: false, time: '10:20 AM'),
    _Message(text: 'Hello! How are you?', isMe: true, time: '10:21 AM'),
    _Message(
      text: 'I am good. What about you?',
      isMe: false,
      time: '10:22 AM',
    ),
    _Message(text: 'Doing great! 😊', isMe: true, time: '10:23 AM'),
    _Message(
      text: 'Are you coming live today?',
      isMe: false,
      time: '10:24 AM',
    ),
  ];

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  void sendMessage() {
    final text = messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add(
        _Message(
          text: text,
          isMe: true,
          time: TimeOfDay.now().format(context),
        ),
      );
      messageController.clear();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildChatInfo(),
          Expanded(child: _buildMessages()),
          _buildMessageInput(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      titleSpacing: 4,
      title: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary,
              size: 19,
            ),
          ),
          _buildAvatar(),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  widget.isGroup ? 'Group conversation' : 'Online',
                  style: const TextStyle(
                    color: AppColors.success,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: _showCallMessage,
          icon: const Icon(
            Icons.call_outlined,
            color: AppColors.purple,
          ),
        ),
        IconButton(
          onPressed: _showVideoMessage,
          icon: const Icon(
            Icons.videocam_outlined,
            color: AppColors.purple,
          ),
        ),
        IconButton(
          onPressed: _showMoreOptions,
          icon: const Icon(
            Icons.more_vert_rounded,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _buildChatInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10),
      color: AppColors.lightPurple,
      child: const Center(
        child: Text(
          'Messages are shown in this demo conversation',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 10,
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 42,
      height: 42,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.brandGradient,
      ),
      alignment: Alignment.center,
      child: Text(
        widget.avatar,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildMessages() {
    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(15, 20, 15, 20),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        return _buildMessageBubble(messages[index]);
      },
    );
  }

  Widget _buildMessageBubble(_Message message) {
    return Align(
      alignment:
      message.isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.76,
        ),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          gradient: message.isMe ? AppColors.brandGradient : null,
          color: message.isMe ? null : AppColors.card,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(17),
            topRight: const Radius.circular(17),
            bottomLeft: Radius.circular(message.isMe ? 17 : 4),
            bottomRight: Radius.circular(message.isMe ? 4 : 17),
          ),
          border: message.isMe
              ? null
              : Border.all(color: AppColors.border),
          boxShadow: [
            if (!message.isMe)
              BoxShadow(
                color: AppColors.purple.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              message.text,
              style: TextStyle(
                color: message.isMe
                    ? Colors.white
                    : AppColors.textPrimary,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              message.time,
              style: TextStyle(
                color: message.isMe
                    ? Colors.white.withOpacity(0.75)
                    : AppColors.textSecondary,
                fontSize: 9,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(
          top: BorderSide(color: AppColors.border),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            IconButton(
              onPressed: _showAttachmentMessage,
              icon: const Icon(
                Icons.add_circle_outline_rounded,
                color: AppColors.pink,
                size: 25,
              ),
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: messageController,
                        minLines: 1,
                        maxLines: 4,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                        ),
                        onSubmitted: (_) => sendMessage(),
                        decoration: const InputDecoration(
                          hintText: 'Type a message...',
                          hintStyle: TextStyle(
                            color: AppColors.muted,
                            fontSize: 13,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _showEmojiMessage,
                      icon: const Icon(
                        Icons.emoji_emotions_outlined,
                        color: AppColors.gold,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: sendMessage,
              child: Container(
                width: 45,
                height: 45,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.brandGradient,
                ),
                child: const Icon(
                  Icons.send_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCallMessage() {
    _showDemoMessage('Voice calling will be integrated later.');
  }

  void _showVideoMessage() {
    _showDemoMessage('Video calling will be integrated later.');
  }

  void _showAttachmentMessage() {
    _showDemoMessage('File and photo sharing will be integrated later.');
  }

  void _showEmojiMessage() {
    _showDemoMessage('Emoji picker will be integrated later.');
  }

  void _showMoreOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _optionTile(Icons.person_outline, 'View profile'),
              _optionTile(
                Icons.notifications_off_outlined,
                'Mute notifications',
              ),
              _optionTile(Icons.block, 'Block user'),
              _optionTile(Icons.report_outlined, 'Report'),
              const SizedBox(height: 15),
            ],
          ),
        );
      },
    );
  }

  Widget _optionTile(IconData icon, String title) {
    return ListTile(
      leading: Icon(icon, color: AppColors.pink),
      title: Text(
        title,
        style: const TextStyle(color: AppColors.textPrimary),
      ),
      onTap: () {
        Navigator.pop(context);
        _showDemoMessage('$title will be available later.');
      },
    );
  }

  void _showDemoMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.textPrimary,
      ),
    );
  }
}

class _Message {
  final String text;
  final bool isMe;
  final String time;

  const _Message({
    required this.text,
    required this.isMe,
    required this.time,
  });
}