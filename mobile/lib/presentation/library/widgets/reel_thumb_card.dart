import 'package:flutter/material.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../domain/entities/reel_entity.dart';
import '../../common/widgets/network_thumbnail.dart';
import '../../feed/widgets/reel_overlay.dart' show formatClipLength;

class ReelThumbCard extends StatelessWidget {
  final ReelEntity reel;
  final VoidCallback onTap;

  const ReelThumbCard({super.key, required this.reel, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                NetworkThumbnail(
                  url: reel.thumbnailUrl,
                  radius: AppRadii.lg,
                  seedText: reel.lessonId,
                ),
                Positioned(
                  left: AppSpacing.sm,
                  bottom: AppSpacing.sm,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                    ),
                    child: Text(formatClipLength(reel.duration),
                        style: AppText.overline.copyWith(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(reel.title,
              style: AppText.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(reel.courseTitle,
              style: AppText.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
