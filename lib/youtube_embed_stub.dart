import 'package:flutter/material.dart';

class YouTubeEmbed extends StatelessWidget {
  const YouTubeEmbed({
    super.key,
    required this.videoId,
    required this.thumbnailUrl,
    this.onProgressChanged,
  });

  final String videoId;
  final String thumbnailUrl;
  final void Function(bool playing, int currentTime, bool isTabHidden)? onProgressChanged;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        color: const Color(0xff242434),
        alignment: Alignment.center,
        child: Text('YouTube embed: $videoId'),
      ),
    );
  }
}
