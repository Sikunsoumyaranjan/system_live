import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:system_live/modules/go_live/live_comment.dart';
import 'package:system_live/modules/go_live/live_gifts.dart';

sealed class LiveActivityEntry {
  const LiveActivityEntry();
}

final class GiftNotice extends LiveActivityEntry {
  const GiftNotice({
    required this.sender,
    required this.gift,
    required this.count,
  });

  final String sender;
  final LiveGift gift;
  final int count;
}

final class CommentNotice extends LiveActivityEntry {
  const CommentNotice(this.comment);

  final LiveComment comment;
}

class LiveRoomActivity extends ChangeNotifier {
  static const _effectTime = Duration(milliseconds: 1200);
  final _history = <LiveActivityEntry>[];
  final _pending = Queue<GiftNotice>();
  Timer? _timer;
  GiftNotice? _effect;
  int _effectId = 0;

  List<LiveActivityEntry> get history => List.unmodifiable(_history);

  void recordComment(LiveComment comment) {
    _insert(CommentNotice(comment));
    notifyListeners();
  }

  void _insert(LiveActivityEntry entry) {
    _history.insert(0, entry);
    if (_history.length > 40) _history.removeLast();
  }

  void recordGift(String sender, LiveGift gift) {
    final previous = _history.firstOrNull;
    final count =
        previous is GiftNotice &&
            previous.sender == sender &&
            previous.gift == gift
        ? previous.count + 1
        : 1;
    final notice = GiftNotice(sender: sender, gift: gift, count: count);
    if (count > 1) {
      _history[0] = notice;
    } else {
      _insert(notice);
    }

    // Keep the feed current during bursts and cap the animation backlog.
    if (_pending.length == 10) _pending.removeLast();
    _pending.addLast(notice);
    if (_timer == null) _playNext();
    notifyListeners();
  }

  void _playNext() {
    _effect = _pending.isEmpty ? null : _pending.removeFirst();
    _effectId++;
    _timer = _effect == null
        ? null
        : Timer(_effectTime, () {
            _playNext();
            notifyListeners();
          });
  }

  void clear() {
    _timer?.cancel();
    _timer = null;
    _effect = null;
    _history.clear();
    _pending.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

class LiveRoomFeed extends StatelessWidget {
  const LiveRoomFeed({super.key, required this.activity});

  static const _visibleRows = 5;
  static const _rowGap = 5.0;
  static const _bottomPadding = 2.0;

  final LiveRoomActivity activity;

  @override
  Widget build(BuildContext context) {
    final rowExtent = LiveGiftNotice.heightFor(context) + _rowGap;
    return ListenableBuilder(
      listenable: activity,
      builder: (context, _) {
        final entries = activity.history;
        if (entries.isEmpty) return const SizedBox.shrink();

        return Align(
          alignment: Alignment.bottomLeft,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: rowExtent * _visibleRows + _bottomPadding,
            ),
            child: ListView.builder(
              key: const PageStorageKey('live-room-feed'),
              primary: false,
              reverse: true,
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(14, 0, 46, _bottomPadding),
              itemExtent: rowExtent,
              itemCount: entries.length,
              itemBuilder: (context, index) {
                return Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: _rowGap),
                    child: switch (entries[index]) {
                      GiftNotice(:final sender, :final gift, :final count) =>
                        LiveGiftNotice(
                          sender: sender,
                          gift: gift,
                          count: count,
                        ),
                      CommentNotice(:final comment) => LiveCommentNotice(
                        comment: comment,
                      ),
                    },
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class LiveGiftEffects extends StatelessWidget {
  const LiveGiftEffects({super.key, required this.activity});

  final LiveRoomActivity activity;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return const SizedBox.shrink();

    return IgnorePointer(
      child: ExcludeSemantics(
        child: Align(
          alignment: const Alignment(0.47, 0.12),
          child: ListenableBuilder(
            listenable: activity,
            builder: (context, _) {
              final gift = activity._effect;
              if (gift == null) return const SizedBox.shrink();

              return _GiftAnimation(
                key: ValueKey(activity._effectId),
                notice: gift,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _GiftAnimation extends StatelessWidget {
  const _GiftAnimation({super.key, required this.notice});

  final GiftNotice notice;

  @override
  Widget build(BuildContext context) {
    final style = switch (notice.gift) {
      LiveGift.rose => (
        accent: const Color(0xFFFFB3BD),
        glow: const Color(0xFFFF395E),
        lift: 44.0,
        tilt: -.19,
      ),
      LiveGift.crown => (
        accent: const Color(0xFFFFEFAC),
        glow: const Color(0xFFFFA53B),
        lift: 28.0,
        tilt: .10,
      ),
      LiveGift.diamond => (
        accent: const Color(0xFFBAFBFF),
        glow: const Color(0xFF583DFB),
        lift: 38.0,
        tilt: .23,
      ),
      LiveGift.heart => (
        accent: const Color(0xFFFFBBEF),
        glow: const Color(0xFFED42AE),
        lift: 51.0,
        tilt: -.12,
      ),
    };

    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        duration: LiveRoomActivity._effectTime,
        tween: Tween(begin: 0, end: 1),
        child: LiveGiftImage(notice.gift, size: 88),
        builder: (context, progress, art) {
          final entrance = Curves.easeOutBack.transform(
            (progress / .31).clamp(0.0, 1.0),
          );
          final leave = Curves.easeIn.transform(
            ((progress - .67) / .33).clamp(0.0, 1.0),
          );
          final opacity = (progress / .11).clamp(0.0, 1.0) * (1 - leave);
          final rise = Curves.easeOutCubic.transform(progress);
          final pulse = notice.gift == LiveGift.heart
              ? math.sin(progress * math.pi * 5) * .06
              : 0.0;

          return Opacity(
            opacity: opacity,
            child: Transform.translate(
              offset: Offset(0, 21 - style.lift * rise),
              child: SizedBox(
                width: 184,
                height: 170,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _GiftBurstPainter(
                          progress: progress,
                          gift: notice.gift,
                          accent: style.accent,
                          glow: style.glow,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 30,
                      child: Transform.rotate(
                        angle:
                            style.tilt *
                            (1 - rise) *
                            math.cos(progress * math.pi * 2),
                        child: Transform.scale(
                          scale: .45 + entrance * .55 + pulse - leave * .14,
                          child: art,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 14,
                      child: Transform.scale(
                        scale: .70 + entrance * .30,
                        child: _GiftComboBadge(
                          notice: notice,
                          accent: style.accent,
                          glow: style.glow,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GiftComboBadge extends StatelessWidget {
  const _GiftComboBadge({
    required this.notice,
    required this.accent,
    required this.glow,
  });

  final GiftNotice notice;
  final Color accent;
  final Color glow;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          colors: [const Color(0xF5220E32), glow.withValues(alpha: .8)],
        ),
        border: Border.all(color: accent.withValues(alpha: .85)),
        boxShadow: [
          BoxShadow(color: glow.withValues(alpha: .58), blurRadius: 15),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              notice.gift.label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                height: 1,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '×${notice.count}',
              style: TextStyle(
                color: accent,
                fontSize: 20,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GiftBurstPainter extends CustomPainter {
  const _GiftBurstPainter({
    required this.progress,
    required this.gift,
    required this.accent,
    required this.glow,
  });

  final double progress;
  final LiveGift gift;
  final Color accent;
  final Color glow;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * .43);
    final spread = Curves.easeOutCubic.transform(progress);
    final radius = 37 + spread * 38;
    final glowBounds = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            accent.withValues(alpha: .67 - spread * .25),
            glow.withValues(alpha: .39),
            glow.withValues(alpha: 0),
          ],
          stops: const [0, .42, 1],
        ).createShader(glowBounds),
    );

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = accent.withValues(alpha: (1 - spread) * .68);
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: radius * 1.94,
        height: radius * .96,
      ),
      ring,
    );

    final spark = Paint();
    for (var index = 0; index < 12; index++) {
      final phase = (progress - (index % 3) * .06).clamp(0.0, 1.0);
      if (phase == 0) continue;
      final angle =
          index * math.pi / 6 + (gift.index.isEven ? 1 : -1) * phase * .6;
      final distance =
          15 + Curves.easeOut.transform(phase) * (45 + (index % 4) * 5);
      final x = center.dx + math.cos(angle) * distance;
      final y = center.dy + math.sin(angle) * distance * .76 - phase * 12;
      final scale = (2 + (index % 3) * 1.3) * (1 - phase * .54);
      spark.color = (index.isEven ? accent : glow).withValues(
        alpha: (phase * 10).clamp(0.0, 1.0) * (1 - phase),
      );

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle * .5);
      canvas.scale(scale);
      _paintSpark(canvas, spark);
      canvas.restore();
    }
  }

  void _paintSpark(Canvas canvas, Paint paint) {
    final path = switch (gift) {
      LiveGift.rose =>
        Path()..addOval(const Rect.fromLTRB(-.55, -1.2, .55, 1.2)),
      LiveGift.crown =>
        Path()
          ..moveTo(0, -1.45)
          ..lineTo(.29, -.31)
          ..lineTo(1.14, 0)
          ..lineTo(.29, .31)
          ..lineTo(0, 1.45)
          ..lineTo(-.29, .31)
          ..lineTo(-1.14, 0)
          ..lineTo(-.29, -.31)
          ..close(),
      LiveGift.diamond =>
        Path()
          ..moveTo(0, -1.18)
          ..lineTo(.8, 0)
          ..lineTo(0, 1.18)
          ..lineTo(-.8, 0)
          ..close(),
      LiveGift.heart =>
        Path()
          ..moveTo(0, 1)
          ..cubicTo(-1.9, -.33, -.76, -1.37, 0, -.65)
          ..cubicTo(.76, -1.37, 1.9, -.33, 0, 1)
          ..close(),
    };
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_GiftBurstPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.gift != gift ||
      oldDelegate.accent != accent ||
      oldDelegate.glow != glow;
}
