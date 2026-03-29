import 'dart:async';
import '../../core/error/result.dart';
import '../../core/utils/logger.dart';
import '../../domain/entities/user.dart';
import '../../domain/entities/account_entity.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/virtual_card.dart';
import '../../domain/entities/beneficiary.dart';
import '../../domain/entities/audit_log.dart';
import '../../domain/entities/fraud_alert.dart';
import '../../domain/entities/sync_item.dart';
import '../../domain/repositories/account_repository.dart';
import '../../domain/repositories/user_repository.dart';
import '../../domain/repositories/card_repository.dart';
import '../../domain/repositories/beneficiary_repository.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../domain/repositories/audit_repository.dart';
import '../../domain/repositories/fraud_repository.dart';
import '../../domain/repositories/kyc_repository.dart';
import '../../domain/repositories/aml_repository.dart';
import '../datasources/local/sync_local_datasource.dart';
import 'sqlite_account_repository.dart';
import 'firebase_account_repository.dart';

import '../../domain/entities/kyc_document.dart';
import '../../domain/entities/aml_report.dart';

/// المستودع الهجين (Hybrid Repository)
/// يطبق استراتيجية Offline-First:
/// 1. القراءة من SQLite أولاً.
/// 2. الكتابة في SQLite ثم إضافة العملية إلى قائمة الانتظار للمزامنة (Sync Queue).
/// 3. العمليات الحساسة (مثل التحويل) تنفذ محلياً وتؤجل مزامنتها.
class HybridAccountRepository implements 
    AccountRepository, 
    UserRepository, 
    CardRepository, 
    BeneficiaryRepository, 
    TransactionRepository, 
    AuditRepository, 
    FraudRepository,
    KYCRepository,
    AMLRepository {
    
  final SqliteAccountRepository _localRepo;
  final FirebaseAccountRepository _cloudRepo;
  final SyncLocalDataSource _syncLocal;

  HybridAccountRepository({
    required SqliteAccountRepository localRepo,
    required FirebaseAccountRepository cloudRepo,
    required SyncLocalDataSource syncLocal,
  })  : _localRepo = localRepo,
        _cloudRepo = cloudRepo,
        _syncLocal = syncLocal;

  // ===================== Users =====================

  @override
  Future<Result<User?>> getUserByUsername(String username) async {
    // دائماً نبحث محلياً أولاً
    return await _localRepo.getUserByUsername(username);
  }

  @override
  Future<Result<void>> saveUser(User user) async {
    try {
      // حفظ محلي
      final localResult = await _localRepo.saveUser(user);
      if (localResult is Failure) return localResult;

      // إضافة لزمام المزامنة
      await _addToSyncQueue(
        entityType: 'user',
        entityId: user.id,
        operation: 'upsert',
        data: user.toJson(),
      );

      _attemptSync();
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error in hybrid saveUser', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<List<User>>> getAllUsers() async {
    return await _localRepo.getAllUsers();
  }

  // ===================== Accounts =====================

  @override
  Future<Result<AccountEntity?>> getAccountById(String accountId) async {
    return await _localRepo.getAccountById(accountId);
  }

  @override
  Future<Result<List<AccountEntity>>> getAccountsByUserId(String userId) async {
    return await _localRepo.getAccountsByUserId(userId);
  }

  @override
  Future<Result<void>> updateAccountBalance(String accountId, int newBalance) async {
    try {
      final localResult = await _localRepo.updateAccountBalance(accountId, newBalance);
      if (localResult is Failure) return localResult;

      await _addToSyncQueue(
        entityType: 'account',
        entityId: accountId,
        operation: 'update_balance',
        data: {'id': accountId, 'balance': newBalance},
      );

      _attemptSync();
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error in hybrid updateAccountBalance', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  // ===================== Transactions =====================

  @override
  Future<Result<void>> saveTransaction(Transaction transaction) async {
    try {
      final localResult = await _localRepo.saveTransaction(transaction);
      if (localResult is Failure) return localResult;

      await _addToSyncQueue(
        entityType: 'transaction',
        entityId: transaction.id.toString(),
        operation: 'insert',
        data: transaction.toJson(),
      );

      _attemptSync();
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error in hybrid saveTransaction', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<List<Transaction>>> getTransactions(String accountId, {int limit = 50}) async {
    return await _localRepo.getTransactions(accountId, limit: limit);
  }

  @override
  Future<Result<void>> performTransfer({
    required String fromAccountId,
    required String toAccountId,
    required int amount,
    required String description,
  }) async {
    try {
      final localResult = await _localRepo.performTransfer(
        fromAccountId: fromAccountId,
        toAccountId: toAccountId,
        amount: amount,
        description: description,
      );
      if (localResult is Failure) return localResult;

      // مزامنة التحويل كعمليتين (سحب وإيداع) أو كعملية تحويل واحدة
      await _addToSyncQueue(
        entityType: 'transfer',
        entityId: 'transfer_${DateTime.now().millisecondsSinceEpoch}',
        operation: 'create',
        data: {
          'fromAccountId': fromAccountId,
          'toAccountId': toAccountId,
          'amount': amount,
          'description': description,
        },
      );

      _attemptSync();
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error in hybrid performTransfer', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  // ===================== Virtual Cards =====================

  @override
  Future<Result<void>> saveVirtualCard(VirtualCard card) async {
    try {
      final localResult = await _localRepo.saveVirtualCard(card);
      if (localResult is Failure) return localResult;

      await _addToSyncQueue(
        entityType: 'card',
        entityId: card.id,
        operation: 'upsert',
        data: card.toJson(),
      );

      _attemptSync();
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error in hybrid saveVirtualCard', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> saveCard(VirtualCard card) => saveVirtualCard(card);

  @override
  Future<Result<void>> saveCardEntity(VirtualCard card) => saveVirtualCard(card);

  @override
  Future<Result<List<VirtualCard>>> getVirtualCards(String accountId) async {
    return await _localRepo.getVirtualCards(accountId);
  }

  @override
  Future<Result<List<VirtualCard>>> getCardsByAccountId(String accountId) => getVirtualCards(accountId);

  @override
  Future<Result<VirtualCard?>> getCard(String cardId) async {
    return await _localRepo.getCard(cardId);
  }

  @override
  Future<Result<VirtualCard?>> getCardById(String cardId) => getCard(cardId);

  @override
  Future<Result<void>> updateCardStatus(String cardId, String status) async {
    try {
      final localResult = await _localRepo.updateCardStatus(cardId, status);
      if (localResult is Failure) return localResult;

      await _addToSyncQueue(
        entityType: 'card',
        entityId: cardId,
        operation: 'update_status',
        data: {'id': cardId, 'status': status},
      );

      _attemptSync();
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error in hybrid updateCardStatus', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> updateCardPin(String cardId, String newPin) async {
    try {
      final localResult = await _localRepo.updateCardPin(cardId, newPin);
      if (localResult is Failure) return localResult;

      await _addToSyncQueue(
        entityType: 'card',
        entityId: cardId,
        operation: 'update_pin',
        data: {'id': cardId, 'pin': newPin},
      );

      _attemptSync();
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error in hybrid updateCardPin', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  // ===================== Beneficiaries =====================

  @override
  Future<Result<List<Beneficiary>>> getBeneficiaries(String userId) async {
    return await _localRepo.getBeneficiaries(userId);
  }

  @override
  Future<Result<void>> addBeneficiary(String userId, String targetUserId) async {
    try {
      final localResult = await _localRepo.addBeneficiary(userId, targetUserId);
      if (localResult is Failure) return localResult;

      await _addToSyncQueue(
        entityType: 'beneficiary',
        entityId: '${userId}_$targetUserId',
        operation: 'insert',
        data: {'userId': userId, 'targetUserId': targetUserId},
      );

      _attemptSync();
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error in hybrid addBeneficiary', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> addBeneficiaryEntity(Beneficiary beneficiary) => addBeneficiary(beneficiary.userId, beneficiary.targetUserId);

  @override
  Future<Result<void>> removeBeneficiary(String userId, String targetUserId) async {
    try {
      final localResult = await _localRepo.removeBeneficiary(userId, targetUserId);
      if (localResult is Failure) return localResult;

      await _addToSyncQueue(
        entityType: 'beneficiary',
        entityId: '${userId}_$targetUserId',
        operation: 'delete',
        data: {'userId': userId, 'targetUserId': targetUserId},
      );

      _attemptSync();
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error in hybrid removeBeneficiary', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> updateUserAvatar(String userId, String avatarUrl) async {
    try {
      final localResult = await _localRepo.updateUserAvatar(userId, avatarUrl);
      if (localResult is Failure) return localResult;

      await _addToSyncQueue(
        entityType: 'user',
        entityId: userId,
        operation: 'update_avatar',
        data: {'id': userId, 'avatarUrl': avatarUrl},
      );

      _attemptSync();
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error in hybrid updateUserAvatar', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  // ===================== User Management =====================

  @override
  Future<Result<void>> updateUserStatus(String userId, bool isBlocked) async {
    try {
      final localResult = await _localRepo.updateUserStatus(userId, isBlocked);
      if (localResult is Failure) return localResult;

      await _addToSyncQueue(
        entityType: 'user',
        entityId: userId,
        operation: 'update_status',
        data: {'id': userId, 'isBlocked': isBlocked},
      );

      _attemptSync();
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error in hybrid updateUserStatus', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> updateUserRole(String userId, UserRole role) async {
    try {
      final localResult = await _localRepo.updateUserRole(userId, role);
      if (localResult is Failure) return localResult;

      await _addToSyncQueue(
        entityType: 'user',
        entityId: userId,
        operation: 'update_role',
        data: {'id': userId, 'role': role.index},
      );

      _attemptSync();
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error in hybrid updateUserRole', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> updateFailedLoginCount(String userId, int count) async {
    try {
      final localResult = await _localRepo.updateFailedLoginCount(userId, count);
      if (localResult is Failure) return localResult;

      await _addToSyncQueue(
        entityType: 'user',
        entityId: userId,
        operation: 'update_login_count',
        data: {'id': userId, 'failedLoginCount': count},
      );

      _attemptSync();
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error in hybrid updateFailedLoginCount', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  // ===================== Audit Logs =====================

  @override
  Future<Result<void>> saveAuditLog(AuditLog log) async {
    try {
      final localResult = await _localRepo.saveAuditLog(log);
      if (localResult is Failure) return localResult;

      await _addToSyncQueue(
        entityType: 'audit_log',
        entityId: log.id.toString(),
        operation: 'insert',
        data: log.toJson(),
      );

      _attemptSync();
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error in hybrid saveAuditLog', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> saveAuditLogEntry(AuditLog log) => saveAuditLog(log);

  @override
  Future<Result<List<AuditLog>>> getAuditLogs() async {
    return await _localRepo.getAuditLogs();
  }

  // ===================== Fraud Alerts =====================

  @override
  Future<Result<void>> saveFraudAlert(FraudAlert alert) async {
    try {
      final localResult = await _localRepo.saveFraudAlert(alert);
      if (localResult is Failure) return localResult;

      await _addToSyncQueue(
        entityType: 'fraud_alert',
        entityId: alert.id.toString(),
        operation: 'insert',
        data: alert.toJson(),
      );

      _attemptSync();
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error in hybrid saveFraudAlert', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> saveFraudAlertEntry(FraudAlert alert) => saveFraudAlert(alert);

  @override
  Future<Result<List<FraudAlert>>> getFraudAlerts() async {
    return await _localRepo.getFraudAlerts();
  }

  @override
  Future<Result<void>> resolveFraudAlert(String alertId) async {
    try {
      final localResult = await _localRepo.resolveFraudAlert(alertId);
      if (localResult is Failure) return localResult;

      await _addToSyncQueue(
        entityType: 'fraud_alert',
        entityId: alertId,
        operation: 'resolve',
        data: {'id': alertId, 'isResolved': true},
      );

      _attemptSync();
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error in hybrid resolveFraudAlert', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  // ===================== Analytics =====================

  @override
  Future<Result<int>> getAllTransactionsCount() async {
    return await _localRepo.getAllTransactionsCount();
  }

  @override
  Future<Result<List<Map<String, dynamic>>>> getAllSystemTransactions({int limit = 50}) async {
    return await _localRepo.getAllSystemTransactions(limit: limit);
  }

  // ===================== KYC =====================

  @override
  Future<Result<void>> saveKYCDocument(KYCDocument doc) async {
    try {
      final localResult = await _localRepo.saveKYCDocument(doc);
      if (localResult is Failure) return localResult;

      await _addToSyncQueue(
        entityType: 'kyc_document',
        entityId: doc.id,
        operation: 'upsert',
        data: doc.toJson(),
      );

      _attemptSync();
      return const Success(null);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<KYCDocument?>> getKYCDocument(String docId) async {
    return await _localRepo.getKYCDocument(docId);
  }

  @override
  Future<Result<List<KYCDocument>>> getKYCSubmissions({DateTime? start, DateTime? end}) async {
    return await _localRepo.getKYCSubmissions(start: start, end: end);
  }

  @override
  Future<Result<void>> updateUserKYCLevel(String userId, KYCLevel level) async {
    try {
      final localResult = await _localRepo.updateUserKYCLevel(userId, level);
      if (localResult is Failure) return localResult;

      await _addToSyncQueue(
        entityType: 'user',
        entityId: userId,
        operation: 'update_kyc_level',
        data: {'id': userId, 'kycLevel': level.index},
      );

      _attemptSync();
      return const Success(null);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  // ===================== AML =====================

  @override
  Future<Result<void>> saveAMLReport(AMLReport report) async {
    try {
      final localResult = await _localRepo.saveAMLReport(report);
      if (localResult is Failure) return localResult;

      await _addToSyncQueue(
        entityType: 'aml_report',
        entityId: '${report.userId}_${report.timestamp.millisecondsSinceEpoch}',
        operation: 'insert',
        data: report.toJson(),
      );

      _attemptSync();
      return const Success(null);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<List<AMLReport>>> getAMLReports(String userId) async {
    return await _localRepo.getAMLReports(userId);
  }

  @override
  Future<Result<List<AMLReport>>> getAllAMLReports({DateTime? start, DateTime? end}) async {
    return await _localRepo.getAllAMLReports(start: start, end: end);
  }

  // ===================== Helper Methods =====================

  Future<void> _addToSyncQueue({
    required String entityType,
    required String entityId,
    required String operation,
    required Map<String, dynamic> data,
  }) async {
    final item = SyncItem(
      id: DateTime.now().millisecondsSinceEpoch,
      entityType: entityType,
      entityId: entityId,
      operation: operation,
      data: data,
      createdAt: DateTime.now(),
    );
    await _syncLocal.addToQueue(item);
  }

  void _attemptSync() {
    // تم التنفيذ في SyncQueueManager
  }

  /// مزامنة العناصر المطلوبة (يتم استدعاؤها خارجياً)
  Future<void> syncPending() async {
    final pending = await _syncLocal.getPendingItems();
    for (var item in pending) {
      try {
        await _syncItem(item);
        await _syncLocal.removeFromQueue(item.id);
      } catch (e) {
        await _syncLocal.incrementRetry(item.id);
        AppLogger.e('Sync failed for item ${item.id}', error: e);
      }
    }
  }

  Future<void> _syncItem(SyncItem item) async {
    // Logic to delegate to _cloudRepo based on entityType and operation
    try {
      switch (item.entityType) {
        case 'user':
          if (item.operation == 'upsert') {
            final user = User.fromJson(item.data);
            await _cloudRepo.saveUser(user);
          } else if (item.operation == 'update_avatar') {
            await _cloudRepo.updateUserAvatar(item.entityId, item.data['avatarUrl']);
          }
          break;
        case 'transaction':
          if (item.operation == 'insert') {
            final tx = Transaction.fromJson(item.data);
            await _cloudRepo.saveTransaction(tx);
          }
          break;
        // ... rest of cases similarly using _cloudRepo
      }
    } catch (e) {
      AppLogger.e('Sync failed for item ${item.id} with _cloudRepo', error: e);
      rethrow;
    }
  }
}
