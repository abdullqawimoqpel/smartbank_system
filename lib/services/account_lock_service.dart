//import '../domain/repositories/hybrid_account_repository.dart';
//import '../domain/entities/user.dart';
//import '../core/error/result.dart';
//import '../core/rate_limit/rate_limit_manager.dart';
//import 'notification_service.dart';
//
///// خدمة قفل الحساب بعد محاولات دخول فاشلة متكررة
//class AccountLockService {
//  final HybridAccountRepository _userRepository;
//  final RateLimitManager _rateLimiter;
//  final NotificationService _notificationService;
//
//  AccountLockService({
//    required HybridAccountRepository userRepository,
//    required RateLimitManager rateLimiter,
//    required NotificationService notificationService,
//  })  : _userRepository = userRepository,
//        _rateLimiter = rateLimiter,
//        _notificationService = notificationService;
//
//  static const int _maxFailedAttempts = 5;
//  static const Duration _lockDuration = Duration(minutes: 30);
//
//  Future<LockResult> recordFailedAttempt(String username) async {
//    final userResult = await _userRepository.getUserByUsername(username);
//    if (userResult is Failure) return LockResult.notFound();
//
//    final user = userResult.data;
//    if (user == null) return LockResult.notFound();
//
//    final newCount = user.failedLoginCount + 1;
//    await _userRepository.updateUserStatus(user.id, false); // Just to test update
//    // Note: The hybrid repo should have a specialized method for failed count if needed,
//    // but here we just update the user with a new count.
//
//    // Actually, HybridAccountRepository implements UserRepository if we set it up.
//    // Let's assume saveUser handles the update.
//    final updatedUser = user.copyWith(failedLoginCount: newCount);
//    await _userRepository.saveUser(updatedUser);
//
//    if (newCount >= _maxFailedAttempts) {
//      await lockAccount(user.id);
//      return LockResult.locked(_lockDuration);
//    }
//    return LockResult.failedAttempts(remaining: _maxFailedAttempts - newCount);
//  }
//
//  Future<void> lockAccount(String userId) async {
//    final userResult = await _userRepository.getUserByUsername(userId);
//    if (userResult is Success<User?> && userResult.data != null) {
//      final updatedUser = userResult.data!.copyWith(isBlocked: true);
//      await _userRepository.saveUser(updatedUser);
//      await _notificationService.sendLocalNotification(
//        title: 'Account Locked',
//        body: 'Your account has been locked due to multiple failed login attempts. It will be unlocked after $_lockDuration.',
//        channelId: 'security_channel',
//      );
//    }
//  }
//
//  Future<bool> unlockAccount(String userId) async {
//    final userResult = await _userRepository.getUserByUsername(userId);
//    if (userResult is Success<User?> && userResult.data != null) {
//      final updatedUser = userResult.data!.copyWith(isBlocked: false, failedLoginCount: 0);
//      await _userRepository.saveUser(updatedUser);
//      return true;
//    }
//    return false;
//  }
//
//  Future<Duration?> getLockRemainingTime(String userId) async {
//    final userResult = await _userRepository.getUserByUsername(userId);
//    if (userResult is Failure) return null;
//    final user = userResult.data;
//    if (user == null || !user.isBlocked) return null;
//    final lockTime = user.lastLoginAt ?? DateTime.now();
//    final unlockTime = lockTime.add(_lockDuration);
//    final remaining = unlockTime.difference(DateTime.now());
//    return remaining.isNegative ? null : remaining;
//  }
//}
//
//class LockResult {
//  final bool isLocked;
//  final bool isNotFound;
//  final int remainingAttempts;
//  final Duration? lockDuration;
//
//  LockResult._({
//    required this.isLocked,
//    required this.isNotFound,
//    required this.remainingAttempts,
//    this.lockDuration,
//  });
//
//  factory LockResult.notFound() => LockResult._(
//    isLocked: false,
//    isNotFound: true,
//    remainingAttempts: 0,
//  );
//
//  factory LockResult.locked(Duration duration) => LockResult._(
//    isLocked: true,
//    isNotFound: false,
//    remainingAttempts: 0,
//    lockDuration: duration,
//  );
//
//  factory LockResult.failedAttempts({required int remaining}) => LockResult._(
//    isLocked: false,
//    isNotFound: false,
//    remainingAttempts: remaining,
//  );
//}

import '../core/error/result.dart';
import '../data/repositories/hybrid_account_repository.dart';
import '../core/rate_limit/rate_limit_manager.dart';
import 'notification_service.dart';

/// خدمة قفل الحساب بعد محاولات دخول فاشلة متكررة
class AccountLockService {
  final HybridAccountRepository _userRepository;
  final RateLimitManager _rateLimiter;
  final NotificationService _notificationService;

  AccountLockService({
    required HybridAccountRepository userRepository,
    required RateLimitManager rateLimiter,
    required NotificationService notificationService,
  })  : _userRepository = userRepository,
        _rateLimiter = rateLimiter,
        _notificationService = notificationService;

  static const int _maxFailedAttempts = 5;
  static const Duration _lockDuration = Duration(minutes: 30);

  Future<LockResult> recordFailedAttempt(String username) async {
    final userResult = await _userRepository.getUserByUsername(username);
    if (userResult is Failure) return LockResult.notFound();

    final user = userResult.data;
    if (user == null) return LockResult.notFound();

    final newCount = user.failedLoginCount + 1;
    await _userRepository.updateFailedLoginCount(user.id, newCount);

    if (newCount >= _maxFailedAttempts) {
      await lockAccount(user.id);
      return LockResult.locked(_lockDuration);
    }
    return LockResult.failedAttempts(remaining: _maxFailedAttempts - newCount);
  }

  Future<void> lockAccount(String userId) async {
    await _userRepository.updateUserStatus(userId, true);
    await _notificationService.sendLocalNotification(
      title: 'Account Locked',
      body:
          'Your account has been locked due to multiple failed login attempts. It will be unlocked after $_lockDuration.',
      channelId: 'security_channel',
    );
  }

  Future<bool> unlockAccount(String userId) async {
    await _userRepository.updateUserStatus(userId, false);
    await _userRepository.updateFailedLoginCount(userId, 0);
    return true;
  }

  Future<Duration?> getLockRemainingTime(String userId) async {
    final userResult = await _userRepository.getUserByUsername(userId);
    if (userResult is Failure) return null;
    final user = userResult.data;
    if (user == null || !user.isBlocked) return null;
    final lockTime = user.lastLoginAt ?? DateTime.now();
    final unlockTime = lockTime.add(_lockDuration);
    final remaining = unlockTime.difference(DateTime.now());
    return remaining.isNegative ? null : remaining;
  }
}

class LockResult {
  final bool isLocked;
  final bool isNotFound;
  final int remainingAttempts;
  final Duration? lockDuration;

  LockResult._({
    required this.isLocked,
    required this.isNotFound,
    required this.remainingAttempts,
    this.lockDuration,
  });

  factory LockResult.notFound() => LockResult._(
        isLocked: false,
        isNotFound: true,
        remainingAttempts: 0,
      );

  factory LockResult.locked(Duration duration) => LockResult._(
        isLocked: true,
        isNotFound: false,
        remainingAttempts: 0,
        lockDuration: duration,
      );

  factory LockResult.failedAttempts({required int remaining}) => LockResult._(
        isLocked: false,
        isNotFound: false,
        remainingAttempts: remaining,
      );
}
