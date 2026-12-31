import 'dart:async';

import 'package:flutter/material.dart';
import 'package:system_live/core/constants/app_colors.dart';
import 'package:system_live/services/api_services.dart';
import 'package:system_live/services/chat_api_service.dart';
import 'package:system_live/services/chat_socket_service.dart';

class ConversationScreen extends StatefulWidget {
  final int conversationId;
  final String name;
  final bool isGroup;

  const ConversationScreen({
    super.key,
    required this.conversationId,
    required this.name,
    this.isGroup = false,
  });

  @override
  State<ConversationScreen> createState() =>
      _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final TextEditingController messageController =
  TextEditingController();

  final ScrollController scrollController =
  ScrollController();

  final ChatSocketService socketService =
      ChatSocketService.instance;

  StreamSubscription<Map<String, dynamic>>? messageSubscription;
  StreamSubscription<String>? connectionSubscription;

  List<Map<String, dynamic>> messages = [];

  String currentUserId = '';
  String socketStatus = 'connecting';

  bool isLoading = true;
  bool isSending = false;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  // ==========================================
  // INITIALIZE CHAT
  // ==========================================

  Future<void> _initializeChat() async {
    currentUserId =
        await ApiService.getCurrentUserId() ?? '';

    if (!mounted) return;

    // Listen for incoming messages.
    messageSubscription = socketService.messages.listen(
      _handleIncomingMessage,
    );

    connectionSubscription =
        socketService.connectionStatus.listen((status) {
          if (!mounted) return;

          setState(() {
            socketStatus = status;
          });
        });

    // Load existing message history.
    await _loadMessages();

    if (!mounted) return;

    // Connect and join conversation room.
    try {
      final joined = await socketService.joinConversation(
        widget.conversationId,
      );

      if (!mounted) return;

      setState(() {
        socketStatus = joined ? 'connected' : 'error';
      });
    } catch (error) {
      debugPrint('Socket join error: $error');

      if (mounted) {
        setState(() {
          socketStatus = 'error';
        });
      }
    }
  }

  // ==========================================
  // LOAD MESSAGE HISTORY
  // ==========================================

  Future<void> _loadMessages() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        hasError = false;
      });
    }

    try {
      final result = await ChatApiService.getMessages(
        conversationId: widget.conversationId,
        limit: 50,
      );

      if (!mounted) return;

      setState(() {
        messages = result;
        isLoading = false;
        hasError = false;
      });

      await ChatApiService.markAsRead(
        conversationId: widget.conversationId,
      );

      _scrollToBottom();
    } catch (error) {
      debugPrint('Message loading error: $error');

      if (!mounted) return;

      setState(() {
        isLoading = false;
        hasError = true;
      });
    }
  }

  // ==========================================
  // HANDLE INCOMING SOCKET MESSAGE
  // ==========================================

  void _handleIncomingMessage(
      Map<String, dynamic> message,
      ) {
    if (!mounted) return;

    final conversationId =
    int.tryParse(
      message['conversation_id']?.toString() ?? '',
    );

    if (conversationId != widget.conversationId) {
      return;
    }

    final messageId = message['id']?.toString();

    // Prevent duplicate messages.
    final alreadyExists = messages.any(
          (item) => item['id']?.toString() == messageId,
    );

    if (alreadyExists) return;

    setState(() {
      messages.add(message);
    });

    final senderId = message['sender_id']?.toString();

    // Mark messages from other participants as read.
    if (senderId != currentUserId) {
      ChatApiService.markAsRead(
        conversationId: widget.conversationId,
      ).catchError((error) {
        debugPrint('Mark as read error: $error');
        return false;
      });
    }

    _scrollToBottom();
  }

  // ==========================================
  // SEND MESSAGE
  // ==========================================

  Future<void> _sendMessage() async {
    final text = messageController.text.trim();

    if (text.isEmpty || isSending) return;

    setState(() {
      isSending = true;
    });

    try {
      final response = await ChatApiService.sendMessage(
        conversationId: widget.conversationId,
        messageText: text,
      );

      messageController.clear();

      // Add the returned message immediately if the
      // socket event has not already added it.
      final sentMessage = response;

      if (sentMessage.isNotEmpty) {
        final messageId = sentMessage['id']?.toString();

        final alreadyExists = messages.any(
              (item) => item['id']?.toString() == messageId,
        );

        if (!alreadyExists && mounted) {
          setState(() {
            messages.add(sentMessage);
          });
        }
      }

      _scrollToBottom();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to send message: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSending = false;
        });
      }
    }
  }

  // ==========================================
  // MESSAGE OWNER
  // ==========================================

  bool _isMyMessage(
      Map<String, dynamic> message,
      ) {
    final senderId =
    message['sender_id']?.toString();

    if (currentUserId.isEmpty || senderId == null) {
      return false;
    }

    return senderId == currentUserId;
  }

  // ==========================================
  // MESSAGE TEXT
  // ==========================================

  String _messageText(
      Map<String, dynamic> message,
      ) {
    return message['message_text']?.toString() ?? '';
  }

  // ==========================================
  // MESSAGE TIME
  // ==========================================

  String _messageTime(
      Map<String, dynamic> message,
      ) {
    final value = message['created_at'];

    if (value == null) return '';

    try {
      final date =
      DateTime.parse(value.toString()).toLocal();

      final hour = date.hour % 12 == 0
          ? 12
          : date.hour % 12;

      final minute =
      date.minute.toString().padLeft(2, '0');

      final period = date.hour >= 12 ? 'PM' : 'AM';

      return '$hour:$minute $period';
    } catch (_) {
      return '';
    }
  }

  // ==========================================
  // SCROLL TO BOTTOM
  // ==========================================

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scrollController.hasClients) {
        return;
      }

      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  // ==========================================
  // DISPOSE
  // ==========================================

  @override
  void dispose() {
    socketService.leaveConversation(widget.conversationId);

    messageSubscription?.cancel();
    connectionSubscription?.cancel();

    messageController.dispose();
    scrollController.dispose();

    super.dispose();
  }

  // ==========================================
  // BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildChatInfo(),
          Expanded(
            child: _buildMessages(),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  // ==========================================
  // APP BAR
  // ==========================================

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: 4,
      title: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary,
              size: 20,
            ),
          ),
          CircleAvatar(
            radius: 21,
            backgroundColor:
            AppColors.purple.withOpacity(0.12),
            child: Text(
              widget.name.isNotEmpty
                  ? widget.name[0].toUpperCase()
                  : '?',
              style: const TextStyle(
                color: AppColors.purple,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),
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
                  widget.isGroup
                      ? 'Group conversation'
                      : 'Chat',
                  style: const TextStyle(
                    color: AppColors.muted,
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
      ],
    );
  }

  // ==========================================
  // CHAT STATUS
  // ==========================================

  Widget _buildChatInfo() {
    final connected = socketStatus == 'connected';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 9),
      color: AppColors.surface,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: connected
                  ? Colors.green
                  : Colors.orange,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 7),
          Text(
            connected
                ? 'Real-time connection active'
                : 'Connecting to chat...',
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // MESSAGE LIST
  // ==========================================

  Widget _buildMessages() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.purple,
        ),
      );
    }

    if (hasError) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Unable to load messages',
              style: TextStyle(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _loadMessages,
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    if (messages.isEmpty) {
      return const Center(
        child: Text(
          'Say hello! Start your conversation.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.purple,
      onRefresh: _loadMessages,
      child: ListView.builder(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(
          14,
          18,
          14,
          18,
        ),
        itemCount: messages.length,
        itemBuilder: (context, index) {
          return _buildMessageBubble(
            messages[index],
          );
        },
      ),
    );
  }

  // ==========================================
  // MESSAGE BUBBLE
  // ==========================================

  Widget _buildMessageBubble(
      Map<String, dynamic> message,
      ) {
    final isMe = _isMyMessage(message);

    return Align(
      alignment: isMe
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth:
          MediaQuery.of(context).size.width * 0.76,
        ),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: isMe
              ? AppColors.purple.withOpacity(0.12)
              : AppColors.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 16),
          ),
          border: Border.all(
            color: isMe
                ? AppColors.purple.withOpacity(0.15)
                : AppColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _messageText(message),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              _messageTime(message),
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // MESSAGE INPUT
  // ==========================================

  Widget _buildMessageInput() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          12,
          10,
          12,
          10,
        ),
        decoration: BoxDecoration(
          color: AppColors.background,
          border: Border(
            top: BorderSide(
              color: AppColors.border,
            ),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: messageController,
                minLines: 1,
                maxLines: 5,
                textCapitalization:
                TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  hintStyle: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 13,
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding:
                  const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius:
                    BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(
                color: AppColors.purple,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed:
                isSending ? null : _sendMessage,
                icon: isSending
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(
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
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Voice calling integration is coming next.',
        ),
      ),
    );
  }

  void _showVideoMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Video calling integration is coming next.',
        ),
      ),
    );
  }
}