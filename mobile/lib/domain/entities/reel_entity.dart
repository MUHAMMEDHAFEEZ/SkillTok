/// One reel = one lesson/segment, with its course context and per-user flags.
class ReelEntity {
  final String lessonId;
  final String title; // the lesson title, shown prominently
  final String courseId;
  final String courseTitle;
  final String instructorName;
  final String? instructorAvatar;
  final String videoUrl; // already proxied by the backend in DEBUG
  final String? thumbnailUrl;
  final double startOffset; // seconds
  final double endOffset; // seconds; <= startOffset means "play to the end"
  final double duration; // clip length in seconds
  final int viewCount;
  final int likeCount;
  final int shareCount;
  final String reason; // recommendation reason ("" when none)
  final bool liked;
  final bool saved;
  final int orderIndex;

  const ReelEntity({
    required this.lessonId,
    required this.title,
    required this.courseId,
    required this.courseTitle,
    required this.instructorName,
    this.instructorAvatar,
    required this.videoUrl,
    this.thumbnailUrl,
    this.startOffset = 0.0,
    this.endOffset = 0.0,
    this.duration = 0.0,
    this.viewCount = 0,
    this.likeCount = 0,
    this.shareCount = 0,
    this.reason = '',
    this.liked = false,
    this.saved = false,
    this.orderIndex = 0,
  });

  /// Start of the clip window.
  Duration get clipStart => Duration(milliseconds: (startOffset * 1000).round());

  /// Whether this reel is a real sub-clip (has a valid end offset).
  bool get hasClipWindow => endOffset > startOffset;

  /// End of the clip window, or null when the reel should play to the natural end.
  Duration? get clipEnd =>
      hasClipWindow ? Duration(milliseconds: (endOffset * 1000).round()) : null;

  ReelEntity copyWith({bool? liked, bool? saved, int? likeCount, int? shareCount}) {
    return ReelEntity(
      lessonId: lessonId,
      title: title,
      courseId: courseId,
      courseTitle: courseTitle,
      instructorName: instructorName,
      instructorAvatar: instructorAvatar,
      videoUrl: videoUrl,
      thumbnailUrl: thumbnailUrl,
      startOffset: startOffset,
      endOffset: endOffset,
      duration: duration,
      viewCount: viewCount,
      likeCount: likeCount ?? this.likeCount,
      shareCount: shareCount ?? this.shareCount,
      reason: reason,
      liked: liked ?? this.liked,
      saved: saved ?? this.saved,
      orderIndex: orderIndex,
    );
  }
}
