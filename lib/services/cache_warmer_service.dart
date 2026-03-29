import '../data/repositories/hybrid_account_repository.dart';
import '../core/cache/cache_manager.dart';
import '../core/error/result.dart';
import '../core/utils/logger.dart';

/// خدمة تسخين التخزين المؤقت (تحميل البيانات مسبقاً)
class CacheWarmerService {
  final HybridAccountRepository _repository;
  final CacheManager _cache;
  final List<WarmupTask> _tasks = [];

  CacheWarmerService({
    required HybridAccountRepository repository,
    required CacheManager cache,
  })  : _repository = repository,
        _cache = cache;

  void registerTask(WarmupTask task) {
    _tasks.add(task);
  }

  Future<void> warmup() async {
    AppLogger.i('Starting cache warmup');
    for (var task in _tasks) {
      try {
        await task.execute(_repository, _cache);
        AppLogger.i('Warmup task completed: ${task.name}');
      } catch (e) {
        AppLogger.e('Warmup task failed: ${task.name}', error: e);
      }
    }
    AppLogger.i('Cache warmup completed');
  }

  Future<void> warmupUser(String userId) async {
    final userResult = await _repository.getUserByUsername(userId);
    if (userResult is Success && userResult.data != null) {
      final user = userResult.data!;
      await _cache.setWithExpiry('user_$userId', user, expiry: const Duration(minutes: 30));
      for (var account in user.accounts) {
        await _cache.setWithExpiry('account_${account.id}', account, expiry: const Duration(minutes: 30));
      }
    }
  }
}

class WarmupTask {
  final String name;
  final Future<void> Function(HybridAccountRepository, CacheManager) execute;

  WarmupTask({required this.name, required this.execute});
}
