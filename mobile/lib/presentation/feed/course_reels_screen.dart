import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_tokens.dart';
import '../../domain/entities/reel_entity.dart';
import '../providers/providers.dart';
import '../common/widgets/state_views.dart';
import 'widgets/reel_feed_view.dart';

/// A single course's lessons as an ordered reel feed.
class CourseReelsScreen extends ConsumerWidget {
  final String courseId;
  final String courseTitle;
  final int initialIndex;

  const CourseReelsScreen({
    super.key,
    required this.courseId,
    this.courseTitle = '',
    this.initialIndex = 0,
  });

  void _track(WidgetRef ref, ReelEntity reel, String action, double pos) {
    ref.read(remoteDataSourceProvider).trackWatch(
          lessonId: reel.lessonId,
          action: action,
          position: pos,
        ).catchError((_) {});
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(courseReelsProvider(courseId));

    Widget body;
    if (state.isLoading && state.reels.isEmpty) {
      body = const Center(child: CircularProgressIndicator(color: AppColors.primary));
    } else if (state.error != null && state.reels.isEmpty) {
      body = ErrorStateView(
        message: state.error!,
        onRetry: () => ref.read(courseReelsProvider(courseId).notifier).load(),
      );
    } else if (state.reels.isEmpty) {
      body = const EmptyState(icon: Icons.video_library_outlined, title: 'No lessons yet');
    } else {
      body = ReelFeedView(
        reels: state.reels,
        initialIndex: initialIndex,
        showProgressAsCourse: true,
        onTrack: (r, a, p) => _track(ref, r, a, p),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(courseTitle, style: AppText.titleM),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: body,
    );
  }
}
