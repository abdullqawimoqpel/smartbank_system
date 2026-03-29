import 'package:get_it/get_it.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:workmanager/workmanager.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:local_auth/local_auth.dart';
import '../../services/firebase_auth_service.dart';
import '../../core/metrics/metrics_collector_service.dart'; // Ensure correct import

// Core
import '../../core/error/result.dart';
import '../../core/utils/encryption.dart';
import '../../core/utils/logger.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/cache/cache_manager.dart';
import '../../core/device/device_info_service.dart';
import '../../core/connectivity/connectivity_service.dart';
import '../../core/health/health_check_service.dart';
// Removed duplicate MetricsCollectorService from services
import '../../core/circuit_breaker/circuit_breaker_service.dart';
import '../../core/rate_limit/rate_limit_manager.dart';
import '../../core/retry/retry_policy_service.dart';
import '../../core/idempotency/idempotency_service.dart';
import '../../core/config/config_service.dart';
import '../../core/feature_toggle/feature_toggle_service.dart';
import '../../core/lifecycle/app_lifecycle_service.dart';
import '../../core/migrations/data_migration_service.dart';
import '../../core/localization/localization_service.dart';
import '../../core/orchestrator/transaction_orchestrator.dart';

// Domain
import '../../domain/repositories/account_repository.dart';
import '../../domain/repositories/user_repository.dart';
import '../../domain/repositories/card_repository.dart';
import '../../domain/repositories/beneficiary_repository.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../domain/repositories/audit_repository.dart';
import '../../domain/repositories/fraud_repository.dart';
import '../../domain/repositories/kyc_repository.dart';
import '../../domain/repositories/aml_repository.dart';

// Data
import '../../data/datasources/local/database_helper.dart';
import '../../data/datasources/local/user_local_datasource.dart';
import '../../data/datasources/local/account_local_datasource.dart';
import '../../data/datasources/local/transaction_local_datasource.dart';
import '../../data/datasources/local/card_local_datasource.dart';
import '../../data/datasources/local/sync_local_datasource.dart';
import '../../data/datasources/local/beneficiary_local_datasource.dart';
import '../../data/datasources/local/audit_local_datasource.dart';
import '../../data/datasources/local/fraud_local_datasource.dart';
import '../../data/datasources/remote/firebase_remote_datasource.dart';
import '../../data/repositories/sqlite_account_repository.dart';
import '../../data/repositories/firebase_account_repository.dart';
import '../../data/repositories/hybrid_account_repository.dart';

// Services
import '../../services/auth_service.dart';
import '../../services/currency_service.dart';
import '../../services/location_service.dart';
import '../../services/fraud_detection_service.dart';
import '../../services/export_service.dart';
import '../../services/sync_manager.dart';
import '../../services/transfer_network_service.dart';
import '../../services/qr_service.dart';
import '../../services/maintenance_mode_service.dart';
import '../../services/version_check_service.dart';
import '../../services/session_recorder_service.dart';
import '../../services/customer_support_service.dart';
import '../../services/batch_processor_service.dart';
import '../../services/cache_warmer_service.dart';
import '../../services/user_feedback_service.dart';
import '../../services/push_notification_manager.dart';
import '../../services/background_sync_service.dart';
import '../../services/secure_backup_service.dart';
import '../../services/audit_report_generator.dart';
import '../../services/kyc_service.dart';
import '../../services/aml_service.dart';
import '../../services/tax_reporting_service.dart';
import '../../services/compliance_officer_service.dart';
import '../../services/account_lock_service.dart';
import '../../services/device_authorization_service.dart';
import '../../services/security_questions_service.dart';
import '../../services/emergency_lock_service.dart';
import '../../services/biometric_auth_service.dart';
import '../../services/notification_preference_service.dart';
import '../../services/audit_logger.dart';
import '../../services/notification_service.dart';
import '../../services/two_factor_auth_service.dart';
import '../../services/bank_service.dart';

// Presentation
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/providers/account_provider.dart';
import '../../presentation/providers/card_provider.dart';
import '../../presentation/providers/admin_provider.dart';
import '../../presentation/providers/settings_provider.dart';

final GetIt getIt = GetIt.instance;

Future<void> init() async {
  // ===================== Core Utilities =====================
  getIt.registerLazySingleton(() => DatabaseHelper());
  getIt.registerLazySingleton(() => FirebaseAuthService());
  getIt.registerLazySingleton(() => Connectivity());
  getIt.registerLazySingleton(() => fb.FirebaseAuth.instance);
  getIt.registerLazySingleton(() => FirebaseFirestore.instance);
  getIt.registerLazySingleton(() => FirebaseRemoteConfig.instance);
  getIt.registerLazySingleton(() => FirebaseStorage.instance);
  getIt.registerLazySingleton(() => FlutterSecureStorage());
  getIt.registerLazySingleton(() => Workmanager());
  getIt.registerLazySingleton(() => FlutterLocalNotificationsPlugin());
  getIt.registerLazySingleton(() => FirebaseMessaging.instance);
  getIt.registerLazySingleton(() => DeviceInfoService());
  getIt.registerLazySingleton(() => ConnectivityService());
  getIt.registerLazySingleton(() => CacheManager());
  getIt.registerLazySingleton(() => ConfigService());
  getIt.registerLazySingleton(() => FeatureToggleService(remoteConfig: getIt<FirebaseRemoteConfig>()));
  getIt.registerLazySingleton(() => AppLifecycleService());
  getIt.registerLazySingleton(() => DataMigrationService(dbHelper: getIt<DatabaseHelper>()));
  getIt.registerLazySingleton(() => LocalizationService());
  getIt.registerLazySingleton(() => EncryptionService());
  getIt.registerLazySingleton(() => AppLogger());
  getIt.registerLazySingleton(() => Formatters());
  getIt.registerLazySingleton(() => Validators());

  final packageInfo = await PackageInfo.fromPlatform();
  getIt.registerSingleton<PackageInfo>(packageInfo);

  final sharedPrefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(sharedPrefs);

  // ===================== Local Data Sources =====================
  getIt.registerLazySingleton(() => UserLocalDataSource());
  getIt.registerLazySingleton(() => AccountLocalDataSource());
  getIt.registerLazySingleton(() => TransactionLocalDataSource());
  getIt.registerLazySingleton(() => CardLocalDataSource());
  getIt.registerLazySingleton(() => SyncLocalDataSource());
  getIt.registerLazySingleton(() => BeneficiaryLocalDataSource());
  getIt.registerLazySingleton(() => AuditLocalDataSource());
  getIt.registerLazySingleton(() => FraudLocalDataSource());

  // ===================== Remote Data Sources =====================
  getIt.registerLazySingleton(() => FirebaseRemoteDataSource());

  // ===================== Repositories =====================
  getIt.registerLazySingleton(() => SqliteAccountRepository(
        userLocal: getIt<UserLocalDataSource>(),
        accountLocal: getIt<AccountLocalDataSource>(),
        transactionLocal: getIt<TransactionLocalDataSource>(),
        cardLocal: getIt<CardLocalDataSource>(),
        beneficiaryLocal: getIt<BeneficiaryLocalDataSource>(),
        auditLocal: getIt<AuditLocalDataSource>(),
        fraudLocal: getIt<FraudLocalDataSource>(),
      ));

  getIt.registerLazySingleton(() => FirebaseAccountRepository(
        remoteDataSource: getIt<FirebaseRemoteDataSource>(),
      ));

  getIt.registerLazySingleton(() => HybridAccountRepository(
        localRepo: getIt<SqliteAccountRepository>(),
        cloudRepo: getIt<FirebaseAccountRepository>(),
        syncLocal: getIt<SyncLocalDataSource>(),
      ));

  // Interface mappings to Hybrid Repository
  getIt.registerLazySingleton<AccountRepository>(() => getIt<HybridAccountRepository>());
  getIt.registerLazySingleton<UserRepository>(() => getIt<HybridAccountRepository>());
  getIt.registerLazySingleton<CardRepository>(() => getIt<HybridAccountRepository>());
  getIt.registerLazySingleton<BeneficiaryRepository>(() => getIt<HybridAccountRepository>());
  getIt.registerLazySingleton<TransactionRepository>(() => getIt<HybridAccountRepository>());
  getIt.registerLazySingleton<AuditRepository>(() => getIt<HybridAccountRepository>());
  getIt.registerLazySingleton<FraudRepository>(() => getIt<HybridAccountRepository>());
  getIt.registerLazySingleton<KYCRepository>(() => getIt<HybridAccountRepository>());
  getIt.registerLazySingleton<AMLRepository>(() => getIt<HybridAccountRepository>());

  // ===================== Services =====================
  getIt.registerLazySingleton(() => NotificationService());
  getIt.registerLazySingleton(() => AuditLogger(
        repository: getIt<AuditRepository>(),
        deviceInfo: getIt<DeviceInfoService>(),
      ));
  getIt.registerLazySingleton(() => AuthService(
        firebaseAuth: getIt<fb.FirebaseAuth>(),
        repository: getIt<HybridAccountRepository>(),
        userLocal: getIt<UserLocalDataSource>(),
      ));
  getIt.registerLazySingleton(() => BankService(
        getIt<UserRepository>(),
        getIt<FirebaseAuthService>(),
      ));
  getIt.registerLazySingleton(() => CurrencyService());
  getIt.registerLazySingleton(() => LocationService());
  getIt.registerLazySingleton(() => FraudDetectionService(
        repository: getIt<HybridAccountRepository>(),
        locationService: getIt<LocationService>(),
      ));
  getIt.registerLazySingleton(() => ExportService());
  getIt.registerLazySingleton(() => SyncManager(
        repository: getIt<HybridAccountRepository>(),
        connectivity: getIt<Connectivity>(),
      ));
  getIt.registerLazySingleton(() => TransferNetworkService());
  getIt.registerLazySingleton(() => QRService());

  getIt.registerLazySingleton(() => MaintenanceModeService(
        remoteConfig: getIt<FirebaseRemoteConfig>(),
        storage: getIt<FlutterSecureStorage>(),
        notificationService: getIt<NotificationService>(),
      ));
  getIt.registerLazySingleton(() => VersionCheckService(
        remoteConfig: getIt<FirebaseRemoteConfig>(),
        packageInfo: getIt<PackageInfo>(),
      ));
  getIt.registerLazySingleton(() => SessionRecorderService(
        storage: getIt<FlutterSecureStorage>(),
      ));
  getIt.registerLazySingleton(() => CustomerSupportService(
        repository: getIt<HybridAccountRepository>(),
        notificationService: getIt<NotificationService>(),
      ));
  getIt.registerLazySingleton(() => BatchProcessorService<Map<String, dynamic>>(
        batchSize: 10,
        interval: const Duration(seconds: 5),
        processor: (batch) async {},
      ));
  getIt.registerLazySingleton(() => CacheWarmerService(
        repository: getIt<HybridAccountRepository>(),
        cache: getIt<CacheManager>(),
      ));
  getIt.registerLazySingleton(() => UserFeedbackService(
        repository: getIt<HybridAccountRepository>(),
        notificationService: getIt<NotificationService>(),
      ));
  getIt.registerLazySingleton(() => PushNotificationManager(
        fcm: getIt<FirebaseMessaging>(),
        notificationService: getIt<NotificationService>(),
      ));
  getIt.registerLazySingleton(() => BackgroundSyncService(getIt<SyncManager>()));
  getIt.registerLazySingleton(() => SecureBackupService(
        storage: getIt<FlutterSecureStorage>(),
        encryptionService: getIt<EncryptionService>(),
      ));
  getIt.registerLazySingleton(() => AuditReportGenerator(
        auditRepository: getIt<AccountRepository>(), // Assuming AccountRepository still works for this, but ideally AuditRepository
        exportService: getIt<ExportService>(),
      ));
  getIt.registerLazySingleton(() => KYCService(
        repository: getIt<HybridAccountRepository>(),
        storage: getIt<FirebaseStorage>(),
        notificationService: getIt<NotificationService>(),
      ));
  getIt.registerLazySingleton(() => AMLService(
        transactionRepository: getIt<HybridAccountRepository>(),
        userRepository: getIt<HybridAccountRepository>(),
        fraudService: getIt<FraudDetectionService>(),
        auditLogger: getIt<AuditLogger>(),
      ));
  getIt.registerLazySingleton(() => TaxReportingService(
        transactionRepository: getIt<HybridAccountRepository>(),
        exportService: getIt<ExportService>(),
      ));
  getIt.registerLazySingleton(() => ComplianceOfficerService(
        amlService: getIt<AMLService>(),
        kycService: getIt<KYCService>(),
        notificationService: getIt<NotificationService>(),
        auditLogger: getIt<AuditLogger>(),
      ));
  getIt.registerLazySingleton(() => AccountLockService(
        userRepository: getIt<HybridAccountRepository>(),
        rateLimiter: getIt<RateLimitManager>(),
        notificationService: getIt<NotificationService>(),
      ));
  getIt.registerLazySingleton(() => DeviceAuthorizationService(
        storage: getIt<FlutterSecureStorage>(),
      ));
  getIt.registerLazySingleton(() => SecurityQuestionsService(
        storage: getIt<FlutterSecureStorage>(),
      ));
  getIt.registerLazySingleton(() => EmergencyLockService(
        repository: getIt<HybridAccountRepository>(),
        notificationService: getIt<NotificationService>(),
      ));
  getIt.registerLazySingleton(() => BiometricAuthService());
  getIt.registerLazySingleton(() => NotificationPreferenceService(
        storage: getIt<FlutterSecureStorage>(),
      ));
  getIt.registerLazySingleton(() => TwoFactorAuthService());

  getIt.registerLazySingleton(() => HealthCheckService(
        dbHelper: getIt<DatabaseHelper>(),
        connectivity: getIt<ConnectivityService>(),
        firestore: getIt<FirebaseFirestore>(),
      ));
  getIt.registerLazySingleton(() => MetricsCollectorService());
  getIt.registerLazySingleton(() => CircuitBreakerService(
        name: 'default',
        failureThreshold: 5,
        timeout: const Duration(seconds: 30),
      ));
  getIt.registerLazySingleton(() => RateLimitManager(
        window: const Duration(minutes: 15),
        maxRequests: 5,
      ));
  getIt.registerLazySingleton(() => RetryPolicyService(
        maxAttempts: 3,
        initialDelay: const Duration(milliseconds: 500),
        backoffMultiplier: 2.0,
      ));
  getIt.registerLazySingleton(() => IdempotencyService(
        storage: getIt<FlutterSecureStorage>(),
      ));
  getIt.registerLazySingleton(() => TransactionOrchestrator(
        accountRepository: getIt<HybridAccountRepository>(),
        currencyService: getIt<CurrencyService>(),
        fraudService: getIt<FraudDetectionService>(),
        notificationService: getIt<NotificationService>(),
        auditLogger: getIt<AuditLogger>(),
        rateLimiter: getIt<RateLimitManager>(),
        circuitBreaker: getIt<CircuitBreakerService>(),
      ));

  // ===================== Providers =====================
  getIt.registerFactory(() => AuthProvider(
        authService: getIt<AuthService>(),
      ));
  getIt.registerFactory(() => AccountProvider(
        repository: getIt<HybridAccountRepository>(),
        currencyService: getIt<CurrencyService>(),
        fraudService: getIt<FraudDetectionService>(),
        locationService: getIt<LocationService>(),
      ));
  getIt.registerFactory(() => CardProvider(
        repository: getIt<HybridAccountRepository>(),
      ));
  getIt.registerFactory(() => AdminProvider(
        repository: getIt<HybridAccountRepository>(),
      ));
  getIt.registerFactory(() => SettingsProvider());

  AppLogger.i('Dependency injection initialized successfully');
}
