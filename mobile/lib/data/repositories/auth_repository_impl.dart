import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final RemoteDataSource _dataSource;
  final FlutterSecureStorage _storage;

  AuthRepositoryImpl(this._dataSource, this._storage);

  @override
  Future<UserEntity> register(
      String username, String email, String password) async {
    final result = await _dataSource.register(username, email, password);
    await _storage.write(key: 'auth_token', value: result['token']);
    return UserEntity(
      id: result['user']['id'],
      username: result['user']['username'],
      email: result['user']['email'],
      isInstructor: result['user']['is_instructor'] ?? false,
      avatar: result['user']['avatar'],
      bio: result['user']['bio'] ?? '',
      learningStreak: result['user']['learning_streak'] ?? 0,
      totalWatchTime: result['user']['total_watch_time'] ?? 0,
    );
  }

  @override
  Future<UserEntity> login(String email, String password) async {
    final result = await _dataSource.login(email, password);
    await _storage.write(key: 'auth_token', value: result['token']);
    return UserEntity(
      id: result['user']['id'],
      username: result['user']['username'],
      email: result['user']['email'],
      isInstructor: result['user']['is_instructor'] ?? false,
      avatar: result['user']['avatar'],
      bio: result['user']['bio'] ?? '',
      learningStreak: result['user']['learning_streak'] ?? 0,
      totalWatchTime: result['user']['total_watch_time'] ?? 0,
    );
  }

  @override
  Future<UserEntity> getCurrentUser() async {
    final user = await _dataSource.getMe();
    return UserEntity(
      id: user.id,
      username: user.username,
      email: user.email,
      isInstructor: user.isInstructor,
      avatar: user.avatar,
      bio: user.bio,
      learningStreak: user.learningStreak,
      totalWatchTime: user.totalWatchTime,
    );
  }

  @override
  Future<bool> isLoggedIn() async {
    final token = await _storage.read(key: 'auth_token');
    return token != null;
  }

  @override
  Future<void> logout() async {
    await _storage.delete(key: 'auth_token');
  }
}
