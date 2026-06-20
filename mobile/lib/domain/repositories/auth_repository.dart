import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity> register(String username, String email, String password);
  Future<UserEntity> login(String email, String password);
  Future<UserEntity> getCurrentUser();
  Future<bool> isLoggedIn();
  Future<void> logout();
}
