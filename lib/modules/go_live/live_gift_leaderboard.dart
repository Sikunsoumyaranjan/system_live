import 'dart:convert';

import 'package:flutter/material.dart';

typedef GiftRank = ({String name, int count});

class LiveGiftLeaderboard {
  static const topic = 'system-live-gift-leaderboard';
  static const requestTopic = 'system-live-gift-leaderboard-request';

  final _scores = <String, GiftRank>{};

  void record(String identity, String name) {
    final previous = _scores[identity];
    _scores[identity] = (
      name: name.characters.take(32).join(),
      count: (previous?.count ?? 0) + 1,
    );
  }

  bool get isEmpty => _scores.isEmpty;

  List<GiftRank> get ranked {
    final positions = _scores.values.toList();
    positions.sort((a, b) {
      final byCount = b.count.compareTo(a.count);
      return byCount == 0 ? a.name.compareTo(b.name) : byCount;
    });
    return positions.take(20).toList(growable: false);
  }

  List<int> snapshot() => utf8.encode(
    jsonEncode([
      for (final entry in ranked) {'name': entry.name, 'count': entry.count},
    ]),
  );

  static List<GiftRank>? readSnapshot(List<int> payload) {
    if (payload.length > 8 * 1024) return null;
    try {
      final decoded = jsonDecode(utf8.decode(payload));
      if (decoded is! List || decoded.length > 20) return null;

      final ranks = <GiftRank>[];
      for (final entry in decoded) {
        if (entry case {'name': final String name, 'count': final int count}
            when name.isNotEmpty && count > 0) {
          ranks.add((name: name.characters.take(32).join(), count: count));
        } else {
          return null;
        }
      }
      return ranks;
    } on FormatException {
      return null;
    }
  }

  void clear() => _scores.clear();
}

class GiftLeaderboardButton extends StatelessWidget {
  const GiftLeaderboardButton({
    super.key,
    required this.ranks,
    required this.onPressed,
  });

  final List<GiftRank> ranks;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: const Color(0xA63D1747),
        side: const BorderSide(color: Color(0x70FFCCF0)),
        minimumSize: const Size(0, 38),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ranks.isEmpty)
            const Icon(
              Icons.emoji_events_rounded,
              size: 17,
              color: Color(0xFFFFCB69),
            )
          else
            for (final (index, entry) in ranks.take(3).indexed)
              Padding(
                padding: const EdgeInsets.only(right: 3),
                child: _RankAvatar(name: entry.name, rank: index + 1, size: 23),
              ),
          const SizedBox(width: 5),
          const Flexible(
            child: Text(
              'Leaderboard',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class GiftLeaderboardSheet extends StatelessWidget {
  const GiftLeaderboardSheet({super.key, required this.ranks});

  final ValueNotifier<List<GiftRank>> ranks;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * .52;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: ValueListenableBuilder(
          valueListenable: ranks,
          builder: (context, items, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Gift Leaderboard',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 22),
                  child: Text(
                    'No gifts sent yet.',
                    style: TextStyle(color: Colors.white70),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: height),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 4,
                        ),
                        leading: _RankAvatar(
                          name: item.name,
                          rank: index + 1,
                          size: 35,
                        ),
                        title: Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white),
                        ),
                        trailing: Text(
                          item.count == 1 ? '1 gift' : '${item.count} gifts',
                          style: const TextStyle(
                            color: Color(0xFFFFBDED),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RankAvatar extends StatelessWidget {
  const _RankAvatar({
    required this.name,
    required this.rank,
    required this.size,
  });

  final String name;
  final int rank;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = switch (rank) {
      1 => const Color(0xFFFFCD63),
      2 => const Color(0xFFDDCDEF),
      3 => const Color(0xFFFFAF7D),
      _ => const Color(0xFFC287DA),
    };
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFF5D2876),
                shape: BoxShape.circle,
                border: Border.all(color: color),
              ),
              child: Center(
                child: Text(
                  name.characters.firstOrNull?.toUpperCase() ?? '?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: size * .41,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -1,
            right: -2,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Text(
                  '$rank',
                  style: const TextStyle(
                    fontSize: 9,
                    color: Color(0xFF281232),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
