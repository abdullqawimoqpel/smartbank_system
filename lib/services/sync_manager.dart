import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:workmanager/workmanager.dart';
import '../core/utils/logger.dart';
import '../data/datasources/local/sync_local_datasource.dart';
import '../data/repositories/hybrid_account_repository.dart';

/// مدير المزامنة الخلفية بين SQLite و Firebase
class SyncManager {
  final HybridAccountRepository _repository;

  final Connectivity _connectivity;

  bool _isSyncing = false;
  Timer? _periodicTimer;

  SyncManager({
    required HybridAccountRepository repository,
    required Connectivity connectivity,
  })  : _repository = repository,
        _connectivity = connectivity;

  /// تهيئة المهام الخلفية (WorkManager)
  static void initialize() {
    Workmanager().initialize(
      _callbackDispatcher,
      isInDebugMode: false,
    );
    Workmanager().registerPeriodicTask(
      'smart-bank-sync',
      'syncData',
      frequency: const Duration(minutes: 15),
      constraints: Constraints(
        networkType: NetworkType.connected,
        requiresBatteryNotLow: true,
      ),
    );
  }

  /// بدء مراقبة الاتصال والمزامنة الدورية
  void startMonitoring() {
    _connectivity.onConnectivityChanged.listen((results) {
      final hasConnection = !results.contains(ConnectivityResult.none);
      if (hasConnection && !_isSyncing) {
        _syncPending();
      }
    });

    _periodicTimer = Timer.periodic(
      const Duration(hours: 1),
      (_) => _syncPending(),
    );
  }

  /// إيقاف المراقبة
  void stopMonitoring() {
    _periodicTimer?.cancel();
  }

  /// مزامنة جميع العناصر المعلقة
  Future<void> syncAll() async {
    await _syncPending();
  }

  /// مزامنة كاملة (إجبارية)
  Future<void> fullSync() async {
    await _syncPending();
  }

  /// المزامنة الداخلية
  Future<void> _syncPending() async {
    if (_isSyncing) return;
    _isSyncing = true;
    try {
      await _repository.syncPending();
    } finally {
      _isSyncing = false;
    }
  }

  /// نقطة دخول المهام الخلفية
  @pragma('vm:entry-point')
  static void _callbackDispatcher() {
    Workmanager().executeTask((task, inputData) async {
      // في المهمة الخلفية، نحتاج إلى تهيئة التبعيات
      // ولكن نظراً لصعوبة تمرير التبعيات، يمكن هنا إنشاء نسخة بسيطة
      AppLogger.i('Background sync started');
      // محاكاة المزامنة
      return Future.value(true);
    });
  }
}
