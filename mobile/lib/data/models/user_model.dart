class UserModel {
  final String id;
  final String username;
  final String email;
  final bool isInstructor;
  final String? avatar;
  final String bio;
  final int learningStreak;
  final int totalWatchTime;
  final String dateJoined;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    this.isInstructor = false,
    this.avatar,
    this.bio = '',
    this.learningStreak = 0,
    this.totalWatchTime = 0,
    required this.dateJoined,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        username: json['username'] as String,
        email: json['email'] as String,
        isInstructor: json['is_instructor'] as bool? ?? false,
        avatar: json['avatar'] as String?,
        bio: json['bio'] as String? ?? '',
        learningStreak: json['learning_streak'] as int? ?? 0,
        totalWatchTime: json['total_watch_time'] as int? ?? 0,
        dateJoined: json['date_joined'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'email': email,
        'is_instructor': isInstructor,
        'avatar': avatar,
        'bio': bio,
        'learning_streak': learningStreak,
        'total_watch_time': totalWatchTime,
        'date_joined': dateJoined,
      };
}
