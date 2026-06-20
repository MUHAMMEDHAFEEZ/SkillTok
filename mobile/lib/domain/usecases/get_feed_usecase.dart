import '../repositories/feed_repository.dart';
import '../entities/lesson_entity.dart';

class GetFeedUseCase {
  final FeedRepository _repository;

  GetFeedUseCase(this._repository);

  Future<List<FeedItemEntity>> call({int limit = 20}) {
    return _repository.getFeed(limit: limit);
  }
}
