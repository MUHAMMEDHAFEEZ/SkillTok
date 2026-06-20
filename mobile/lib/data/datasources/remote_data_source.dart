import '../../core/api/api_client.dart';
import '../models/user_model.dart';
import '../models/lesson_model.dart';
import '../models/course_model.dart';
import '../models/analytics_model.dart';
import '../models/reel_model.dart';

class RemoteDataSource {
  final ApiClient _client;

  RemoteDataSource(this._client);

  Future<Map<String, dynamic>> register(
      String username, String email, String password) async {
    final response = await _client.post('/auth/register/', data: {
      'username': username,
      'email': email,
      'password': password,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _client.post('/auth/login/', data: {
      'email': email,
      'password': password,
    });
    return response.data;
  }

  Future<UserModel> getMe() async {
    final response = await _client.get('/auth/me/');
    return UserModel.fromJson(response.data);
  }

  Future<List<CourseModel>> getCourses({int page = 1}) async {
    final response = await _client.get('/courses/', params: {'page': page});
    final data = response.data;
    if (data is Map && data.containsKey('results')) {
      return (data['results'] as List)
          .map((e) => CourseModel.fromJson(e))
          .toList();
    }
    return (data as List).map((e) => CourseModel.fromJson(e)).toList();
  }

  Future<List<CourseModel>> getAllCourses() async {
    final response = await _client.get('/courses/', params: {'limit': 100});
    final data = response.data;
    if (data is Map && data.containsKey('results')) {
      return (data['results'] as List)
          .map((e) => CourseModel.fromJson(e))
          .toList();
    }
    return (data as List).map((e) => CourseModel.fromJson(e)).toList();
  }

  Future<CourseDetailModel> getCourseDetail(String id) async {
    final response = await _client.get('/courses/$id/');
    return CourseDetailModel.fromJson(response.data);
  }

  Future<List<FeedItemModel>> getFeed({int limit = 20}) async {
    final response = await _client.get('/feed/', params: {'limit': limit});
    return (response.data as List)
        .map((e) => FeedItemModel.fromJson(e))
        .toList();
  }

  Future<List<CourseFeedItemModel>> getCourseFeed({int limit = 10}) async {
    final response = await _client.get('/feed/courses/', params: {'limit': limit});
    return (response.data as List)
        .map((e) => CourseFeedItemModel.fromJson(e))
        .toList();
  }

  Future<LessonModel> getLessonDetail(String id) async {
    final response = await _client.get('/lessons/$id/');
    return LessonModel.fromJson(response.data);
  }

  // ── Reels ──
  Future<List<ReelModel>> getReelFeed({int limit = 20}) async {
    final response = await _client.get('/feed/reels/', params: {'limit': limit});
    return (response.data as List).map((e) => ReelModel.fromJson(e)).toList();
  }

  Future<List<ReelModel>> getCourseReels(String courseId) async {
    final response = await _client.get('/courses/$courseId/lessons/');
    return (response.data as List).map((e) => ReelModel.fromJson(e)).toList();
  }

  // ── Social ──
  Future<int> like(String lessonId) async {
    final r = await _client.post('/social/likes/$lessonId/');
    return (r.data['like_count'] as num?)?.toInt() ?? 0;
  }

  Future<int> unlike(String lessonId) async {
    final r = await _client.delete('/social/likes/$lessonId/');
    return (r.data['like_count'] as num?)?.toInt() ?? 0;
  }

  Future<void> bookmark(String lessonId) =>
      _client.post('/social/bookmarks/$lessonId/');

  Future<void> unbookmark(String lessonId) =>
      _client.delete('/social/bookmarks/$lessonId/');

  Future<int> share(String lessonId) async {
    final r = await _client.post('/social/share/$lessonId/');
    return (r.data['share_count'] as num?)?.toInt() ?? 0;
  }

  Future<List<ReelModel>> getLikes() async {
    final r = await _client.get('/social/likes/');
    return (r.data as List).map((e) => ReelModel.fromJson(e)).toList();
  }

  Future<List<ReelModel>> getBookmarks() async {
    final r = await _client.get('/social/bookmarks/');
    return (r.data as List).map((e) => ReelModel.fromJson(e)).toList();
  }

  // ── Upload job status ──
  Future<Map<String, dynamic>> getUploadJob(String jobId) async {
    final r = await _client.get('/creator/upload/$jobId/');
    return Map<String, dynamic>.from(r.data as Map);
  }

  Future<void> trackWatch({
    required String lessonId,
    required String action,
    double position = 0.0,
  }) async {
    await _client.post('/track/watch/', data: {
      'lesson': lessonId,
      'action': action,
      'position': position,
    });
  }

  Future<Map<String, dynamic>> uploadVideo({
    required String courseId,
    required String videoUrl,
    String? moduleId,
    double duration = 0.0,
    String splitStrategy = 'time-based',
    int targetClipDuration = 120,
  }) async {
    final response = await _client.post('/creator/upload/', data: {
      'course': courseId,
      if (moduleId != null) 'module': moduleId,
      'original_video_url': videoUrl,
      'original_video_duration': duration,
      'split_strategy': splitStrategy,
      'target_clip_duration': targetClipDuration,
    });
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<CreatorDashboardModel> getCreatorDashboard() async {
    final response = await _client.get('/creator/dashboard/');
    return CreatorDashboardModel.fromJson(response.data);
  }

  Future<CreatorAnalyticsModel> getCreatorAnalytics() async {
    final response = await _client.get('/creator/analytics/');
    return CreatorAnalyticsModel.fromJson(response.data);
  }

  Future<List<LessonModel>> getCreatorVideos() async {
    final response = await _client.get('/creator/videos/');
    return (response.data as List)
        .map((e) => LessonModel.fromJson(e))
        .toList();
  }
}
