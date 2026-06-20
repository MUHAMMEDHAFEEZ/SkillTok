import '../entities/reel_entity.dart';

abstract class SocialRepository {
  Future<int> like(String lessonId);
  Future<int> unlike(String lessonId);
  Future<void> bookmark(String lessonId);
  Future<void> unbookmark(String lessonId);
  Future<int> share(String lessonId);
  Future<List<ReelEntity>> likes();
  Future<List<ReelEntity>> bookmarks();
}
