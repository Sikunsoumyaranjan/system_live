import 'package:flutter/material.dart';
import 'package:system_live/app/widgets/entry_design.dart';

class ChatAvatar extends StatelessWidget {
  const ChatAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.assetPath,
    this.size = 48,
  });

  final String name;
  final String? imageUrl;
  final String? assetPath;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(
      color: const Color(0xFFF1DDFB),
      child: Center(
        child: Text(
          name.trim().characters.firstOrNull?.toUpperCase() ?? '?',
          style: TextStyle(
            color: entryAccent,
            fontSize: size * .36,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
    final url = Uri.tryParse(imageUrl ?? '');
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: entryGradient,
        ),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: ClipOval(
                child: assetPath != null
                    ? Image.asset(
                        assetPath!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => fallback,
                      )
                    : url != null &&
                          (url.scheme == 'https' || url.scheme == 'http')
                    ? Image.network(
                        url.toString(),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => fallback,
                      )
                    : fallback,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
