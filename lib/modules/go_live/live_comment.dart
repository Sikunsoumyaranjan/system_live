import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:system_live/services/livekit_service.dart';

typedef LiveComment = ({String sender, String message});

const liveCommentMaxBytes = 1200;

LiveComment? readLiveComment(DataReceivedEvent event) {
  if (event.topic != LiveKitService.liveChatTopic ||
      event.data.length > liveCommentMaxBytes) {
    return null;
  }

  final message = utf8.decode(event.data, allowMalformed: true).trim();
  if (message.isEmpty) return null;

  final name = event.participant?.name.trim();
  return (
    sender: name == null || name.isEmpty ? 'Viewer' : name,
    message: message,
  );
}

class LiveCommentNotice extends StatelessWidget {
  const LiveCommentNotice({super.key, required this.comment});

  final LiveComment comment;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '${comment.sender}: ${comment.message}',
      excludeFromSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xA63D1747),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.person_outline, color: Colors.white, size: 15),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                '${comment.sender}  ${comment.message}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  height: 1.25,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
