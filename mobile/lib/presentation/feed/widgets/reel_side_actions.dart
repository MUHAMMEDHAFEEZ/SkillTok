import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/errors/error_handler.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../domain/entities/reel_entity.dart';
import '../../providers/providers.dart';
import 'reel_overlay.dart' show formatCount;

/// Right-rail actions: Like (count), Save, Share, Fullscreen.
/// Reads liked/saved live from the SocialController so toggles reflect everywhere.
class ReelSideActions extends ConsumerWidget {
  final ReelEntity reel;
  final VoidCallback onFullscreen;

  const ReelSideActions({super.key, required this.reel, required this.onFullscreen});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(socialControllerProvider);
    final social = ref.read(socialControllerProvider.notifier);
    final liked = social.isLiked(reel);
    final saved = social.isSaved(reel);
    final likeCount = social.likeCountOf(reel);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ActionButton(
          icon: liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: liked ? AppColors.accentLike : Colors.white,
          label: likeCount > 0 ? formatCount(likeCount) : 'Like',
          active: liked,
          onTap: () async {
            try {
              await social.toggleLike(reel);
            } catch (e) {
              if (context.mounted) showError(context, e);
            }
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        _ActionButton(
          icon: saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          color: saved ? AppColors.primary : Colors.white,
          label: saved ? 'Saved' : 'Save',
          active: saved,
          onTap: () async {
            try {
              await social.toggleSave(reel);
            } catch (e) {
              if (context.mounted) showError(context, e);
            }
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        _ActionButton(
          icon: Icons.ios_share_rounded,
          color: Colors.white,
          label: 'Share',
          active: false,
          onTap: () async {
            try {
              await social.share(reel);
            } catch (_) {/* non-blocking */}
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Shared — link copied to clipboard')),
              );
            }
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        _ActionButton(
          icon: Icons.fullscreen_rounded,
          color: Colors.white,
          label: 'Fullscreen',
          active: false,
          onTap: onFullscreen,
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.color,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          AnimatedScale(
            scale: active ? 1.12 : 1.0,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutBack,
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.28),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 26),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(label, style: AppText.overline.copyWith(color: Colors.white)),
        ],
      ),
    );
  }
}
