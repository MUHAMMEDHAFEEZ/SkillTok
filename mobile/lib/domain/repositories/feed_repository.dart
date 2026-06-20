import '../entities/lesson_entity.dart';

abstract class FeedRepository {
  Future<List<FeedItemEntity>> getFeed({int limit = 20});
}
