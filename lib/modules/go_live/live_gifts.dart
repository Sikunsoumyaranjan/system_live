import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';

enum LiveGift {
  rose('Rose', emoji: '🌹'),
  crown('Crown', asset: 'assets/images/home/crown_glow.png'),
  diamond('Diamond', asset: 'assets/images/home/diamond.png'),
  heart('Heart', asset: 'assets/images/home/heart_glow.png');

  const LiveGift(this.label, {this.asset, this.emoji});

  static const topic = 'system-live-gift';
  final String label;
  final String? asset;
  final String? emoji;

  List<int> get payload => utf8.encode(name);

  static LiveGift? fromPayload(List<int> bytes) {
    if (bytes.isEmpty || bytes.length > 16) return null;
    final name = utf8.decode(bytes, allowMalformed: true);
    return values.where((gift) => gift.name == name).firstOrNull;
  }
}

class LiveGiftNotice extends StatelessWidget {
  const LiveGiftNotice({
    super.key,
    required this.sender,
    required this.gift,
    this.count = 1,
  });

  final String sender;
  final LiveGift gift;
  final int count;

  static const _iconSize = 26.0;
  static const _verticalPadding = 5.0;
  static const _fontSize = 12.0;
  static const _lineHeight = 1.25;

  static double heightFor(BuildContext context) {
    final textHeight =
        MediaQuery.textScalerOf(context).scale(_fontSize) * _lineHeight;
    return math.max(_iconSize, textHeight.ceilToDouble()) +
        2 * _verticalPadding;
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xEA3C134C), Color(0xCA9F2473)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0x65FFB9E8)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          9,
          _verticalPadding,
          12,
          _verticalPadding,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            LiveGiftImage(gift, size: _iconSize),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                '$sender sent ${gift.label}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: _fontSize,
                  height: _lineHeight,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '×$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: _fontSize,
                height: _lineHeight,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LiveGiftPicker extends StatefulWidget {
  const LiveGiftPicker({
    super.key,
    required this.hostName,
    required this.preview,
  });

  final String hostName;
  final bool preview;

  @override
  State<LiveGiftPicker> createState() => _LiveGiftPickerState();
}

class _LiveGiftPickerState extends State<LiveGiftPicker> {
  static const _pink = Color(0xFFFF16AE);
  static const _purple = Color(0xFF8D0AF3);
  LiveGift _selected = LiveGift.rose;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Send a gift',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              widget.preview
                  ? 'Try a free gift for ${widget.hostName} in this preview.'
                  : 'Choose a free gift for ${widget.hostName}.',
              style: const TextStyle(color: Color(0xFFDDC5EA)),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                const gap = 8.0;
                final columns = constraints.maxWidth >= 344 ? 4 : 2;
                final width =
                    (constraints.maxWidth - gap * (columns - 1)) / columns;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final gift in LiveGift.values)
                      SizedBox(width: width, child: _choice(gift)),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            Material(
              clipBehavior: Clip.antiAlias,
              borderRadius: BorderRadius.circular(28),
              child: Ink(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [_pink, _purple]),
                ),
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 48),
                    textStyle: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  onPressed: () => Navigator.pop(context, _selected),
                  child: Text('Send ${_selected.label}'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _choice(LiveGift gift) {
    final selected = gift == _selected;
    const radius = BorderRadius.all(Radius.circular(15));

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? const Color(0xFF5A205E) : const Color(0xFF33203F),
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: () => setState(() => _selected = gift),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: selected ? const Color(0xFFFF85D7) : Colors.white24,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 2),
              child: Column(
                children: [
                  LiveGiftImage(gift, size: 34),
                  const SizedBox(height: 5),
                  Text(
                    gift.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LiveGiftImage extends StatelessWidget {
  const LiveGiftImage(this.gift, {required this.size});

  final LiveGift gift;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (gift.asset case final asset?) {
      return Image.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      );
    }

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: FittedBox(child: Text(gift.emoji!)),
      ),
    );
  }
}
