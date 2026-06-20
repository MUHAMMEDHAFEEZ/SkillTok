import 'package:dio/dio.dart';
import '../../domain/entities/reel_entity.dart';
import '../../domain/repositories/reel_repository.dart';
import '../datasources/remote_data_source.dart';

class ReelRepositoryImpl implements ReelRepository {
  final RemoteDataSource _ds;
  ReelRepositoryImpl(this._ds);

  @override
  Future<List<ReelEntity>> getMainFeed({int limit = 20}) async {
    try {
      final reels = await _ds.getReelFeed(limit: limit);
      return reels.map((r) => r.toEntity()).toList();
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return _flattenCourseFeed(limit: limit); // resilience if backend lags
      }
      rethrow;
    }
  }

  @override
  Future<List<ReelEntity>> getCourseReels(String courseId) async {
    final reels = await _ds.getCourseReels(courseId);
    return reels.map((r) => r.toEntity()).toList();
  }

  /// Fallback: build the flat reel list from the existing course feed.
  Future<List<ReelEntity>> _flattenCourseFeed({int limit = 20}) async {
    final courses = await _ds.getCourseFeed(limit: limit);
    final out = <ReelEntity>[];
    for (final c in courses) {
      for (var i = 0; i < c.lessons.length; i++) {
        final l = c.lessons[i];
        out.add(ReelEntity(
          lessonId: l.id,
          title: l.title,
          courseId: c.course.id,
          courseTitle: c.course.title,
          instructorName: c.course.instructorName,
          videoUrl: l.videoUrl,
          thumbnailUrl: l.thumbnailUrl,
          startOffset: l.startOffset,
          endOffset: l.endOffset,
          duration: l.duration,
          viewCount: l.viewCount,
          reason: i == 0 ? c.reason : '',
          orderIndex: l.orderIndex,
        ));
      }
    }
    return out;
  }
}
