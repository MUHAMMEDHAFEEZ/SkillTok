class CourseEntity {
  final String id;
  final String title;
  final String description;
  final String? thumbnail;
  final String category;
  final String instructorName;
  final int lessonCount;

  CourseEntity({
    required this.id,
    required this.title,
    this.description = '',
    this.thumbnail,
    this.category = '',
    this.instructorName = '',
    this.lessonCount = 0,
  });
}
