enum ChatSample {
  pooja('Pooja', 'host_pooja.jpg', 'Hi… are you there? 💕', 2, 2),
  riya('Riya', 'host_riya.jpg', 'Let’s go live together? 🎥', 10, 1),
  neha('Neha', 'host_neha.jpg', 'Okay 👍', 25, 0),
  sakshi('Sakshi', 'creator_04.jpg', 'Thank you so much ❤️', 60, 0),
  anjali('Anjali', 'creator_06.jpg', 'See you soon 👋', 120, 0),
  kavya('Kavya', 'creator_08.jpg', 'Nice stream today! 🔥', 180, 0);

  const ChatSample(
    this.displayName,
    this.photo,
    this.previewText,
    this.minutesAgo,
    this.unread,
  );

  static const viewerId = 'sample-viewer';
  static const creatorId = 'sample-creator';

  final String displayName;
  final String photo;
  final String previewText;
  final int minutesAgo;
  final int unread;

  String get avatarAsset => 'assets/creators/$photo';

  Map<String, dynamic> inboxRow(DateTime now) => {
    'conversation_id': -(index + 1),
    'display_name': displayName,
    'last_message': previewText,
    'last_message_time': now
        .subtract(Duration(minutes: minutesAgo))
        .toIso8601String(),
    'unread_count': unread,
    'sample': this,
  };

  List<Map<String, dynamic>> history(DateTime now) {
    final last = now.subtract(Duration(minutes: minutesAgo));
    return [
      {
        'id': 1,
        'sender_id': creatorId,
        'message_text': 'Hey! Thanks for joining my stream ✨',
        'created_at': last
            .subtract(const Duration(minutes: 10))
            .toIso8601String(),
      },
      {
        'id': 2,
        'sender_id': viewerId,
        'message_text': 'I had fun! When are you going live again?',
        'created_at': last
            .subtract(const Duration(minutes: 5))
            .toIso8601String(),
      },
      {
        'id': 3,
        'sender_id': creatorId,
        'message_text': previewText,
        'created_at': last.toIso8601String(),
      },
    ];
  }
}
