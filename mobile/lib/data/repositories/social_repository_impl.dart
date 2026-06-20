import '../../domain/entities/reel_entity.dart';
import '../../domain/repositories/social_repository.dart';
import '../datasources/remote_data_source.dart';

class SocialRepositoryImpl implements SocialRepository {
  final RemoteDataSource _ds;
  SocialRepositoryImpl(this._ds);

  @override
  Future<int> like(String lessonId) => _ds.like(lessonId);

  @override
  Future<int> unlike(String lessonId) => _ds.unlike(lessonId);

  @override
  Future<void> bookmark(String lessonId) => _ds.bookmark(lessonId);

  @override
  Future<void> unbookmark(String lessonId) => _ds.unbookmark(lessonId);

  @override
  Future<int> share(String lessonId) => _ds.share(lessonId);

  @override
  Future<List<ReelEntity>> likes() async =>
      (await _ds.getLikes()).map((r) => r.toEntity()).toList();

  @override
  Future<List<ReelEntity>> bookmarks() async =>
      (await _ds.getBookmarks()).map((r) => r.toEntity()).toList();
}
