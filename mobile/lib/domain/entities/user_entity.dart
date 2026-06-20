class UserEntity {
  final String id;
  final String username;
  final String email;
  final bool isInstructor;
  final String? avatar;
  final String bio;
  final int learningStreak;
  final int totalWatchTime;

  UserEntity({
    required this.id,
    required this.username,
    required this.email,
    this.isInstructor = false,
    this.avatar,
    this.bio = '',
    this.learningStreak = 0,
    this.totalWatchTime = 0,
  });
}
