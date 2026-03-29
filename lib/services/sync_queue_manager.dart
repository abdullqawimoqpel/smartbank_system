import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../domain/repositories/account_repository.dart';
import '../data/repositories/hybrid_account_repository.dart';
import '../core/utils/logger.dart';
import '../core/di/injection.dart';

/// مسئول عن معالجة قائمة انتظار المزامنة (sync_queue) في الخلفية
class SyncQueueManager {
  final HybridAccountRepository _repository;
  final Connectivity _connectivity;
  Timer? _timer;
  bool _isSyncing = false;

  SyncQueueManager({
    HybridAccountRepository? repository,
    Connectivity? connectivity,
  })  : _repository = repository ?? getIt<AccountRepository>() as HybridAccountRepository,
        _connectivity = connectivity ?? getIt<Connectivity>();

  /// بدء المزامنة الدورية
  void start({Duration interval = const Duration(minutes: 5)}) {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => attemptSync());
    AppLogger.i('SyncQueueManager started with interval: ${interval.inMinutes} min');
    
    // مراقبة الاتصال للمزامنة فور عودة الإنترنت
    _connectivity.onConnectivityChanged.listen((result) {
      if (result.any((r) => r != ConnectivityResult.none)) {
        attemptSync();
      }
    });
  }

  /// محاولة مزامنة العناصر المعلقة
  Future<void> attemptSync() async {
    if (_isSyncing) return;
    
    final connectivity = await _connectivity.checkConnectivity();
    if (connectivity.every((r) => r == ConnectivityResult.none)) {
      AppLogger.d('SyncQueueManager: No internet, skipping sync');
      return;
    }

    _isSyncing = true;
    try {
      AppLogger.d('SyncQueueManager: Starting sync of pending items...');
      await _repository.syncPending();
      AppLogger.i('SyncQueueManager: Sync completed successfully');
    } catch (e, s) {
      AppLogger.e('SyncQueueManager: Sync failed', error: e, stackTrace: s);
    } finally {
      _isSyncing = false;
    }
  }

  /// إيقاف المزامنة الدورية
  void stop() {
    _timer?.cancel();
    _timer = null;
    AppLogger.i('SyncQueueManager stopped');
  }
}
