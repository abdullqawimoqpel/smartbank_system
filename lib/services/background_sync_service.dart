import 'package:workmanager/workmanager.dart';
import 'sync_manager.dart';
import '../core/utils/logger.dart';

/// خدمة المزامنة في الخلفية (Workmanager integration)
class BackgroundSyncService {
  final SyncManager _syncManager;

  BackgroundSyncService(this._syncManager);

  /// تهيئة المهام الخلفية
  static void initialize() {
    Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: false,
    );
  }

  /// تسجيل مهمة مزامنة دورية
  static void registerPeriodicSync() {
    Workmanager().registerPeriodicTask(
      'periodic-sync-task',
      'syncData',
      frequency: const Duration(minutes: 15),
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
    );
  }

  /// نقطة دخول المهام الخلفية
  @pragma('vm:entry-point')
  static void callbackDispatcher() {
    Workmanager().executeTask((task, inputData) async {
      AppLogger.i('Background Sync Task Started: $task');
      // في التنفيذ الحقيقي، نحتاج إلى الوصول إلى SyncManager
      // يمكن استخدام GetIt هنا إذا كان مهيئاً
      return Future.value(true);
    });
  }
}
