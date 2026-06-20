import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_tokens.dart';
import '../../domain/entities/reel_entity.dart';
import '../providers/providers.dart';
import '../common/widgets/shimmer_box.dart';
import '../common/widgets/state_views.dart';
import '../feed/library_reels_screen.dart';
import 'widgets/reel_thumb_card.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Library'),
          bottom: TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textTertiary,
            indicatorColor: AppColors.primary,
            indicatorSize: TabBarIndicatorSize.label,
            labelStyle: AppText.bodyStrong,
            tabs: const [Tab(text: 'Liked'), Tab(text: 'Saved')],
          ),
        ),
        body: TabBarView(
          children: [
            _ReelGrid(
              provider: likedReelsProvider,
              emptyIcon: Icons.favorite_border_rounded,
              emptyTitle: 'No likes yet',
              emptySubtitle: 'Double-tap a reel or tap the heart to like it.',
            ),
            _ReelGrid(
              provider: savedReelsProvider,
              emptyIcon: Icons.bookmark_border_rounded,
              emptyTitle: 'Nothing saved yet',
              emptySubtitle: 'Tap the bookmark on any reel to save it here.',
            ),
          ],
        ),
      ),
    );
  }
}

class _ReelGrid extends ConsumerWidget {
  final AutoDisposeFutureProvider<List<ReelEntity>> provider;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptySubtitle;

  const _ReelGrid({
    required this.provider,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptySubtitle,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(provider);
    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface1,
      onRefresh: () async => ref.invalidate(provider),
      child: async.when(
        loading: () => const ShimmerGrid(),
        error: (e, _) => ErrorStateView(message: '$e', onRetry: () => ref.invalidate(provider)),
        data: (reels) {
          if (reels.isEmpty) {
            return ListView(
              children: [
                const SizedBox(height: 120),
                EmptyState(icon: emptyIcon, title: emptyTitle, subtitle: emptySubtitle),
              ],
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(AppSpacing.lg),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppSpacing.md,
              mainAxisSpacing: AppSpacing.lg,
              childAspectRatio: 0.72,
            ),
            itemCount: reels.length,
            itemBuilder: (context, i) => ReelThumbCard(
              reel: reels[i],
              onTap: () async {
                await Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => LibraryReelsScreen(reels: reels, initialIndex: i),
                ));
                ref.invalidate(provider); // reflect any un-like/un-save on return
              },
            ),
          );
        },
      ),
    );
  }
}
