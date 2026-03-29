import '../entities/user.dart';
import '../../core/error/result.dart';

abstract class UserRepository {
  Future<Result<User?>> getUserByUsername(String username);
  Future<Result<void>> saveUser(User user);
  Future<Result<List<User>>> getAllUsers();
  Future<Result<void>> updateUserStatus(String userId, bool isBlocked);
  Future<Result<void>> updateUserRole(String userId, UserRole role);
  Future<Result<void>> updateFailedLoginCount(String userId, int count);
  Future<Result<void>> updateUserAvatar(String userId, String avatarUrl);
}
