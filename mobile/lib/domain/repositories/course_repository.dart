import '../entities/course_entity.dart';
import '../entities/lesson_entity.dart';

abstract class CourseRepository {
  Future<List<CourseEntity>> getCourses({int page = 1});
  Future<CourseEntity> getCourseDetail(String id);
  Future<LessonEntity> getLessonDetail(String id);
  Future<void> trackWatch(String lessonId, String action, {double position = 0.0});
}
