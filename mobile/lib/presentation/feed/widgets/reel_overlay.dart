import 'package:flutter/material.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../domain/entities/reel_entity.dart';

String formatCount(int n) {
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
  return '$n';
}

String formatClipLength(double seconds) {
  final s = seconds.round();
  if (s < 60) return '${s}s';
  final m = s ~/ 60;
  final r = s % 60;
  return r == 0 ? '${m}m' : '${m}m ${r}s';
}

/// Bottom title block over the reel: lesson title + course/instructor + meta.
class ReelOverlay extends StatelessWidget {
  final ReelEntity reel;
  final VoidCallback? onCourseTap;

  const ReelOverlay({super.key, required this.reel, this.onCourseTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.xl, 84, AppSpacing.lg),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: AppColors.scrimBottom,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(reel.title,
              style: AppText.display.copyWith(fontSize: 22, height: 1.2),
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: AppSpacing.sm),
          GestureDetector(
            onTap: onCourseTap,
            child: Row(
              children: [
                const Icon(Icons.school_rounded, size: 15, color: AppColors.accentInfo),
                const SizedBox(width: AppSpacing.xs + 2),
                Flexible(
                  child: Text(
                    '${reel.courseTitle}  ·  ${reel.instructorName}',
                    style: AppText.bodyStrong.copyWith(color: Colors.white),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${formatClipLength(reel.duration)}  ·  ${formatCount(reel.viewCount)} views',
            style: AppText.caption.copyWith(color: Colors.white60),
          ),
        ],
      ),
    );
  }
}
