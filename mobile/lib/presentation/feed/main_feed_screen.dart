import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_tokens.dart';
import '../../domain/entities/reel_entity.dart';
import '../providers/providers.dart';
import '../common/widgets/state_views.dart';
import 'course_reels_screen.dart';
import 'widgets/reel_feed_view.dart';

class MainFeedScreen extends ConsumerStatefulWidget {
  const MainFeedScreen({super.key});

  @override
  ConsumerState<MainFeedScreen> createState() => _MainFeedScreenState();
}

class _MainFeedScreenState extends ConsumerState<MainFeedScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(reelFeedProvider.notifier).load();
    });
  }

  void _track(ReelEntity reel, String action, double pos) {
    // fire-and-forget; analytics must never block playback
    ref.read(remoteDataSourceProvider).trackWatch(
          lessonId: reel.lessonId,
          action: action,
          position: pos,
        ).catchError((_) {});
  }

  void _openCourse(ReelEntity reel) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => CourseReelsScreen(courseId: reel.courseId, courseTitle: reel.courseTitle),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(reelFeedProvider);
    final isActive = ref.watch(selectedTabProvider) == 0;

    Widget body;
    if (state.isLoading && state.reels.isEmpty) {
      body = const _FeedLoading();
    } else if (state.error != null && state.reels.isEmpty) {
      body = ErrorStateView(
        message: state.error!,
        onRetry: () => ref.read(reelFeedProvider.notifier).load(),
      );
    } else if (state.reels.isEmpty) {
      body = const EmptyState(
        icon: Icons.bolt_rounded,
        title: 'No reels yet',
        subtitle: 'Check back soon for fresh lessons.',
      );
    } else {
      body = ReelFeedView(
        reels: state.reels,
        active: isActive,
        onTrack: _track,
        onCourseTap: _openCourse,
      );
    }

    return Scaffold(backgroundColor: Colors.black, body: body);
  }
}

class _FeedLoading extends StatelessWidget {
  const _FeedLoading();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Colors.black,
      child: Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );
  }
}
