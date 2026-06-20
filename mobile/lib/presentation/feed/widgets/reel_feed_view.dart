import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../domain/entities/reel_entity.dart';
import '../../providers/providers.dart';
import '../../common/widgets/network_thumbnail.dart';
import '../video_fullscreen_screen.dart';
import 'reason_badge.dart';
import 'reel_overlay.dart';
import 'reel_progress_bar.dart';
import 'reel_side_actions.dart';

class _Slot {
  VideoPlayerController? controller;
  bool ready = false;
  bool failed = false;
}

/// Reusable vertical reel feed: one lesson per page, clipped to its offset
/// window, with a bounded 3-controller pool (current ± 1) to cap memory.
class ReelFeedView extends ConsumerStatefulWidget {
  final List<ReelEntity> reels;
  final int initialIndex;
  final bool showProgressAsCourse;
  final bool active;
  final ValueChanged<int>? onPageSettled;
  final void Function(ReelEntity reel, String action, double positionSec)? onTrack;
  final void Function(ReelEntity reel)? onCourseTap;

  const ReelFeedView({
    super.key,
    required this.reels,
    this.initialIndex = 0,
    this.showProgressAsCourse = false,
    this.active = true,
    this.onPageSettled,
    this.onTrack,
    this.onCourseTap,
  });

  @override
  ConsumerState<ReelFeedView> createState() => _ReelFeedViewState();
}

class _ReelFeedViewState extends ConsumerState<ReelFeedView>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  late final PageController _page;
  final Map<int, _Slot> _slots = {};
  int _current = 0;
  bool _isSeeking = false;
  bool _completedFired = false;
  bool _fullscreenActive = false;

  VoidCallback? _activeListener;
  int? _activeListenerIndex;

  late final AnimationController _burst;
  Offset _burstPos = Offset.zero;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _current = widget.initialIndex.clamp(0, widget.reels.length - 1);
    _page = PageController(initialPage: _current);
    _burst = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureWindow(_current));
  }

  @override
  void didUpdateWidget(covariant ReelFeedView old) {
    super.didUpdateWidget(old);
    if (!widget.active && old.active) {
      _slots[_current]?.controller?.pause();
    } else if (widget.active && !old.active) {
      _slots[_current]?.controller?.play();
    }
    if (!_sameReels(old.reels, widget.reels)) {
      _disposeAll();
      _current = _current.clamp(0, widget.reels.length - 1);
      _ensureWindow(_current);
    }
  }

  bool _sameReels(List<ReelEntity> a, List<ReelEntity> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length || a.isEmpty) return a.length == b.length;
    return a.first.lessonId == b.first.lessonId && a.last.lessonId == b.last.lessonId;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _detachActiveListener();
    _disposeAll();
    _burst.dispose();
    _page.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _slots[_current]?.controller?.pause();
    } else if (state == AppLifecycleState.resumed && widget.active && !_fullscreenActive) {
      _slots[_current]?.controller?.play();
    }
  }

  void _disposeAll() {
    for (final s in _slots.values) {
      s.controller?.dispose();
    }
    _slots.clear();
  }

  void _ensureWindow(int center) {
    final keep = <int>{center - 1, center, center + 1}
      ..removeWhere((i) => i < 0 || i >= widget.reels.length);
    for (final k in _slots.keys.toList()) {
      if (!keep.contains(k) && !(_fullscreenActive && k == _current)) {
        _slots[k]!.controller?.dispose();
        _slots.remove(k);
      }
    }
    for (final i in keep) {
      _ensureSlot(i);
    }
  }

  void _ensureSlot(int i) {
    if (_slots.containsKey(i)) return;
    final slot = _Slot();
    _slots[i] = slot;
    final reel = widget.reels[i];
    final c = VideoPlayerController.networkUrl(Uri.parse(reel.videoUrl));
    slot.controller = c;
    c.setLooping(false);
    c.initialize().then((_) {
      if (!mounted) {
        c.dispose();
        return;
      }
      slot.ready = true;
      c.seekTo(reel.clipStart);
      if (i == _current && widget.active) {
        c.setVolume(1.0);
        c.play();
        _attachListener(i);
        _track(reel, 'play', reel.startOffset);
      }
      setState(() {});
    }).catchError((e) {
      if (!mounted) return;
      slot.failed = true;
      setState(() {});
    });
  }

  void _attachListener(int i) {
    _detachActiveListener();
    final c = _slots[i]?.controller;
    if (c == null) return;
    _activeListenerIndex = i;
    _activeListener = () => _tick(i);
    c.addListener(_activeListener!);
  }

  void _detachActiveListener() {
    if (_activeListener != null && _activeListenerIndex != null) {
      _slots[_activeListenerIndex!]?.controller?.removeListener(_activeListener!);
    }
    _activeListener = null;
    _activeListenerIndex = null;
  }

  void _tick(int i) {
    if (!mounted || i != _current || _isSeeking) return;
    final c = _slots[i]?.controller;
    final reel = widget.reels[i];
    if (c == null || !c.value.isInitialized) return;
    final pos = c.value.position;
    final end = reel.clipEnd ?? c.value.duration;
    if (end > Duration.zero && pos >= end - const Duration(milliseconds: 60)) {
      if (!_completedFired) {
        _completedFired = true;
        _track(reel, 'complete', reel.endOffset);
      }
      _isSeeking = true;
      c.seekTo(reel.clipStart).then((_) {
        if (!mounted) return;
        _isSeeking = false;
        _completedFired = false;
        c.play();
      });
    }
  }

  void _onPageChanged(int p) {
    final prev = _current;
    _slots[prev]?.controller?.pause();
    _detachActiveListener();
    if (prev != p && prev < widget.reels.length) {
      _track(widget.reels[prev], 'pause', _posOf(prev));
    }
    _current = p;
    _isSeeking = false;
    _completedFired = false;
    _ensureWindow(p);
    final slot = _slots[p];
    if (slot?.ready == true && widget.active) {
      final reel = widget.reels[p];
      slot!.controller!.seekTo(reel.clipStart);
      slot.controller!.setVolume(1.0);
      slot.controller!.play();
      _attachListener(p);
      _track(reel, 'play', reel.startOffset);
    }
    widget.onPageSettled?.call(p);
    setState(() {});
  }

  double _posOf(int i) {
    final c = _slots[i]?.controller;
    return c == null ? 0.0 : c.value.position.inMilliseconds / 1000.0;
  }

  void _track(ReelEntity reel, String action, double pos) {
    widget.onTrack?.call(reel, action, pos);
  }

  void _togglePlay() {
    final c = _slots[_current]?.controller;
    if (c == null || !c.value.isInitialized) return;
    final reel = widget.reels[_current];
    if (c.value.isPlaying) {
      c.pause();
      _track(reel, 'pause', _posOf(_current));
    } else {
      c.play();
      _track(reel, 'play', _posOf(_current));
    }
    setState(() {});
  }

  void _onDoubleTap(Offset pos) {
    _burstPos = pos;
    _burst.forward(from: 0);
    final reel = widget.reels[_current];
    ref.read(socialControllerProvider.notifier).likeOnly(reel).catchError((_) {});
  }

  void _openFullscreen() {
    final c = _slots[_current]?.controller;
    if (c == null || !c.value.isInitialized) return;
    final reel = widget.reels[_current];
    c.pause();
    _fullscreenActive = true;
    Navigator.of(context)
        .push(MaterialPageRoute(
          builder: (_) => VideoFullscreenScreen(controller: c, title: reel.title),
        ))
        .then((_) {
      _fullscreenActive = false;
      if (mounted && widget.active) c.play();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.reels.isEmpty) {
      return const ColoredBox(color: Colors.black);
    }
    return ColoredBox(
      color: Colors.black,
      child: PageView.builder(
        controller: _page,
        scrollDirection: Axis.vertical,
        onPageChanged: _onPageChanged,
        itemCount: widget.reels.length,
        itemBuilder: (context, index) => _buildPage(index),
      ),
    );
  }

  Widget _buildPage(int index) {
    final reel = widget.reels[index];
    final slot = _slots[index];
    final isCurrent = index == _current;
    final ready = slot?.ready == true;
    final failed = slot?.failed == true;
    final padTop = MediaQuery.of(context).padding.top;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Video / placeholder
        if (ready && slot!.controller != null)
          GestureDetector(
            onTap: _togglePlay,
            onDoubleTapDown: (d) => _onDoubleTap(d.localPosition),
            onDoubleTap: () {},
            child: _VideoFitted(controller: slot.controller!),
          )
        else
          Positioned.fill(
            child: Stack(
              fit: StackFit.expand,
              children: [
                NetworkThumbnail(url: reel.thumbnailUrl, radius: 0, seedText: reel.lessonId),
                Container(color: Colors.black.withOpacity(0.35)),
                Center(
                  child: failed
                      ? _RetryTile(onRetry: () {
                          setState(() => _slots.remove(index));
                          _ensureSlot(index);
                        })
                      : const SizedBox(
                          width: 34,
                          height: 34,
                          child: CircularProgressIndicator(color: Colors.white70, strokeWidth: 3),
                        ),
                ),
              ],
            ),
          ),

        // Center play glyph when paused
        if (isCurrent && ready && !(slot!.controller!.value.isPlaying))
          const IgnorePointer(
            child: Center(
              child: Icon(Icons.play_arrow_rounded, size: 76, color: Colors.white70),
            ),
          ),

        // Like burst
        if (isCurrent)
          AnimatedBuilder(
            animation: _burst,
            builder: (context, _) {
              if (_burst.isDismissed) return const SizedBox.shrink();
              final v = _burst.value;
              final scale = v < 0.4 ? (v / 0.4) * 1.2 : 1.2 - (v - 0.4) * 0.2;
              return Positioned(
                left: _burstPos.dx - 50,
                top: _burstPos.dy - 50,
                child: Opacity(
                  opacity: (1 - v).clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: scale,
                    child: const Icon(Icons.favorite_rounded, color: AppColors.accentLike, size: 100),
                  ),
                ),
              );
            },
          ),

        // Top chrome
        Positioned(
          top: padTop + 12,
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          child: widget.showProgressAsCourse
              ? Row(
                  children: [
                    _CoursePill(current: index + 1, total: widget.reels.length),
                  ],
                )
              : (reel.reason.isNotEmpty
                  ? Align(
                      alignment: Alignment.topLeft,
                      child: ReasonBadge(reason: reel.reason),
                    )
                  : const SizedBox.shrink()),
        ),

        // Bottom info
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: ReelOverlay(
            reel: reel,
            onCourseTap: widget.onCourseTap == null ? null : () => widget.onCourseTap!(reel),
          ),
        ),

        // Right actions
        Positioned(
          right: AppSpacing.md,
          bottom: 140,
          child: ReelSideActions(reel: reel, onFullscreen: _openFullscreen),
        ),

        // Clip progress bar
        if (ready)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ReelProgressBar(
              controller: slot!.controller!,
              clipStart: reel.clipStart,
              clipEnd: reel.clipEnd,
            ),
          ),
      ],
    );
  }
}

class _VideoFitted extends StatelessWidget {
  final VideoPlayerController controller;
  const _VideoFitted({required this.controller});

  @override
  Widget build(BuildContext context) {
    final size = controller.value.size;
    final fit = size.width > size.height ? BoxFit.contain : BoxFit.cover;
    return Container(
      color: Colors.black,
      alignment: Alignment.center,
      child: FittedBox(
        fit: fit,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: VideoPlayer(controller),
        ),
      ),
    );
  }
}

class _CoursePill extends StatelessWidget {
  final int current;
  final int total;
  const _CoursePill({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.4),
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.playlist_play_rounded, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text('$current / $total', style: AppText.overline.copyWith(color: Colors.white)),
        ],
      ),
    );
  }
}

class _RetryTile extends StatelessWidget {
  final VoidCallback onRetry;
  const _RetryTile({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.error_outline_rounded, color: Colors.white70, size: 40),
        const SizedBox(height: AppSpacing.sm),
        Text('Could not load video', style: AppText.caption.copyWith(color: Colors.white70)),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: const Text('Retry'),
        ),
      ],
    );
  }
}
