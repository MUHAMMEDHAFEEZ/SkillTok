class WatchEventModel {
  final String? id;
  final String lesson;
  final String action;
  final double position;

  WatchEventModel({
    this.id,
    required this.lesson,
    required this.action,
    this.position = 0.0,
  });

  Map<String, dynamic> toJson() => {
        'lesson': lesson,
        'action': action,
        'position': position,
      };
}

class CreatorDashboardModel {
  final List<DashboardCourseModel> courses;
  final int totalViews;
  final int totalStudents;
  final int totalCourses;
  final List<UploadJobModel> recentUploads;

  CreatorDashboardModel({
    this.courses = const [],
    this.totalViews = 0,
    this.totalStudents = 0,
    this.totalCourses = 0,
    this.recentUploads = const [],
  });

  factory CreatorDashboardModel.fromJson(Map<String, dynamic> json) =>
      CreatorDashboardModel(
        courses: (json['courses'] as List<dynamic>?)
                ?.map((e) => DashboardCourseModel.fromJson(e))
                .toList() ??
            [],
        totalViews: json['total_views'] as int? ?? 0,
        totalStudents: json['total_students'] as int? ?? 0,
        totalCourses: json['total_courses'] as int? ?? 0,
        recentUploads: (json['recent_uploads'] as List<dynamic>?)
                ?.map((e) => UploadJobModel.fromJson(e))
                .toList() ??
            [],
      );
}

class DashboardCourseModel {
  final String id;
  final String title;
  final String? thumbnail;
  final bool isPublished;
  final int totalViews;
  final int totalLessons;
  final double avgWatchTime;
  final int totalStudents;
  final String createdAt;

  DashboardCourseModel({
    required this.id,
    required this.title,
    this.thumbnail,
    this.isPublished = false,
    this.totalViews = 0,
    this.totalLessons = 0,
    this.avgWatchTime = 0.0,
    this.totalStudents = 0,
    required this.createdAt,
  });

  factory DashboardCourseModel.fromJson(Map<String, dynamic> json) =>
      DashboardCourseModel(
        id: json['id'] as String,
        title: json['title'] as String,
        thumbnail: json['thumbnail'] as String?,
        isPublished: json['is_published'] as bool? ?? false,
        totalViews: json['total_views'] as int? ?? 0,
        totalLessons: json['total_lessons'] as int? ?? 0,
        avgWatchTime: (json['avg_watch_time'] as num?)?.toDouble() ?? 0.0,
        totalStudents: json['total_students'] as int? ?? 0,
        createdAt: json['created_at'] as String,
      );
}

class UploadJobModel {
  final String id;
  final String course;
  final String? module;
  final String originalVideoUrl;
  final String status;
  final String splitStrategy;
  final String createdAt;

  UploadJobModel({
    required this.id,
    required this.course,
    this.module,
    required this.originalVideoUrl,
    required this.status,
    this.splitStrategy = 'time-based',
    required this.createdAt,
  });

  factory UploadJobModel.fromJson(Map<String, dynamic> json) => UploadJobModel(
        id: json['id'] as String,
        course: json['course'] as String,
        module: json['module'] as String?,
        originalVideoUrl: json['original_video_url'] as String,
        status: json['status'] as String,
        splitStrategy: json['split_strategy'] as String? ?? 'time-based',
        createdAt: json['created_at'] as String,
      );
}

class CreatorAnalyticsModel {
  final int totalViews;
  final double totalWatchTimeHours;
  final double avgCompletionRate;
  final List<CoursePerformanceModel> performanceByCourse;

  CreatorAnalyticsModel({
    this.totalViews = 0,
    this.totalWatchTimeHours = 0.0,
    this.avgCompletionRate = 0.0,
    this.performanceByCourse = const [],
  });

  factory CreatorAnalyticsModel.fromJson(Map<String, dynamic> json) =>
      CreatorAnalyticsModel(
        totalViews: json['total_views'] as int? ?? 0,
        totalWatchTimeHours:
            (json['total_watch_time_hours'] as num?)?.toDouble() ?? 0.0,
        avgCompletionRate:
            (json['avg_completion_rate'] as num?)?.toDouble() ?? 0.0,
        performanceByCourse: (json['performance_by_course'] as List<dynamic>?)
                ?.map((e) => CoursePerformanceModel.fromJson(e))
                .toList() ??
            [],
      );
}

class CoursePerformanceModel {
  final String courseId;
  final String courseTitle;
  final int views;
  final double avgCompletion;
  final double avgWatchTime;

  CoursePerformanceModel({
    required this.courseId,
    required this.courseTitle,
    this.views = 0,
    this.avgCompletion = 0.0,
    this.avgWatchTime = 0.0,
  });

  factory CoursePerformanceModel.fromJson(Map<String, dynamic> json) =>
      CoursePerformanceModel(
        courseId: json['course_id'] as String,
        courseTitle: json['course_title'] as String,
        views: json['views'] as int? ?? 0,
        avgCompletion: (json['avg_completion'] as num?)?.toDouble() ?? 0.0,
        avgWatchTime: (json['avg_watch_time'] as num?)?.toDouble() ?? 0.0,
      );
}
