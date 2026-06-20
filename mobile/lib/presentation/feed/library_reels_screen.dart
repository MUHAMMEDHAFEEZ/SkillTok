import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/reel_entity.dart';
import '../providers/providers.dart';
import 'widgets/reel_feed_view.dart';

/// Swipe through a fixed list of reels (e.g. the user's liked/saved items),
/// opened at a chosen index.
class LibraryReelsScreen extends ConsumerWidget {
  final List<ReelEntity> reels;
  final int initialIndex;
  final String title;

  const LibraryReelsScreen({
    super.key,
    required this.reels,
    this.initialIndex = 0,
    this.title = '',
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(title),
      ),
      body: ReelFeedView(
        reels: reels,
        initialIndex: initialIndex,
        onTrack: (r, a, p) => ref.read(remoteDataSourceProvider).trackWatch(
              lessonId: r.lessonId,
              action: a,
              position: p,
            ).catchError((_) {}),
      ),
    );
  }
}
