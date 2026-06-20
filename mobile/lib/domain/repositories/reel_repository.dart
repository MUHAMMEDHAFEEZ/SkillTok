import '../entities/reel_entity.dart';

abstract class ReelRepository {
  Future<List<ReelEntity>> getMainFeed({int limit = 20});
  Future<List<ReelEntity>> getCourseReels(String courseId);
}
