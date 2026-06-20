import '../../domain/entities/reel_entity.dart';

/// Parses the flat reel shape from `/feed/reels/`, `/courses/{id}/lessons/`, and
/// `/social/{likes,bookmarks}/`. Nullable-safe; `liked`/`saved` default to false
/// so it also parses payloads that predate the social fields.
class ReelModel {
  final String id;
  final String title;
  final String courseId;
  final String courseTitle;
  final String instructorName;
  final String? instructorAvatar;
  final String videoUrl;
  final String? thumbnailUrl;
  final double startOffset;
  final double endOffset;
  final double duration;
  final int viewCount;
  final int likeCount;
  final int shareCount;
  final String reason;
  final bool liked;
  final bool saved;
  final int orderIndex;

  ReelModel({
    required this.id,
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

  factory ReelModel.fromJson(Map<String, dynamic> json) => ReelModel(
        id: (json['lesson_id'] ?? json['id']) as String,
        title: json['title'] as String? ?? '',
        courseId: json['course_id'] as String? ?? '',
        courseTitle: json['course_title'] as String? ?? '',
        instructorName: json['instructor_name'] as String? ?? '',
        instructorAvatar: json['instructor_avatar'] as String?,
        videoUrl: json['video_url'] as String,
        thumbnailUrl: json['thumbnail_url'] as String?,
        startOffset: (json['start_offset'] as num?)?.toDouble() ?? 0.0,
        endOffset: (json['end_offset'] as num?)?.toDouble() ?? 0.0,
        duration: (json['duration'] as num?)?.toDouble() ?? 0.0,
        viewCount: (json['view_count'] as num?)?.toInt() ?? 0,
        likeCount: (json['like_count'] as num?)?.toInt() ?? 0,
        shareCount: (json['share_count'] as num?)?.toInt() ?? 0,
        reason: json['reason'] as String? ?? '',
        liked: json['liked'] as bool? ?? false,
        saved: json['saved'] as bool? ?? false,
        orderIndex: (json['order_index'] as num?)?.toInt() ?? 0,
      );

  ReelEntity toEntity() => ReelEntity(
        lessonId: id,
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
        likeCount: likeCount,
        shareCount: shareCount,
        reason: reason,
        liked: liked,
        saved: saved,
        orderIndex: orderIndex,
      );
}
