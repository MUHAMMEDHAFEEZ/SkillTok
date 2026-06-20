import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../../core/theme/app_tokens.dart';

/// A thin progress line mapped to the reel's clip window (start..end), bound to
/// the live controller value.
class ReelProgressBar extends StatelessWidget {
  final VideoPlayerController controller;
  final Duration clipStart;
  final Duration? clipEnd;

  const ReelProgressBar({
    super.key,
    required this.controller,
    required this.clipStart,
    this.clipEnd,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final end = clipEnd ?? value.duration;
        final span = (end - clipStart).inMilliseconds;
        final done = (value.position - clipStart).inMilliseconds;
        final t = span <= 0 ? 0.0 : (done / span).clamp(0.0, 1.0);
        return LinearProgressIndicator(
          value: t,
          minHeight: 2.5,
          backgroundColor: Colors.white.withOpacity(0.16),
          valueColor: const AlwaysStoppedAnimation(AppColors.primary),
        );
      },
    );
  }
}
