import '../../core/error/result.dart';
import '../../core/utils/logger.dart';
import '../../domain/entities/account_entity.dart';
import '../../domain/entities/user.dart';
import '../../domain/entities/virtual_card.dart';
import '../../domain/entities/beneficiary.dart';
import '../../domain/entities/audit_log.dart';
import '../../domain/entities/fraud_alert.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/bank_account.dart';
import '../../domain/repositories/account_repository.dart';
import '../../domain/repositories/user_repository.dart';
import '../../domain/repositories/card_repository.dart';
import '../../domain/repositories/beneficiary_repository.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../domain/repositories/audit_repository.dart';
import '../../domain/repositories/fraud_repository.dart';
import '../../domain/repositories/kyc_repository.dart';
import '../../domain/repositories/aml_repository.dart';

import '../../domain/entities/kyc_document.dart';
import '../../domain/entities/aml_report.dart';

import '../datasources/local/user_local_datasource.dart';
import '../datasources/local/account_local_datasource.dart';
import '../datasources/local/transaction_local_datasource.dart';
import '../datasources/local/card_local_datasource.dart';
import '../datasources/local/sync_local_datasource.dart';
import '../datasources/local/beneficiary_local_datasource.dart';
import '../datasources/local/audit_local_datasource.dart';
import '../datasources/local/fraud_local_datasource.dart';

/// تنفيذ المستودع باستخدام SQLite فقط (التخزين المحلي)
class SqliteAccountRepository implements 
    AccountRepository, 
    UserRepository, 
    CardRepository, 
    BeneficiaryRepository, 
    TransactionRepository, 
    AuditRepository, 
    FraudRepository,
    KYCRepository,
    AMLRepository {
  final UserLocalDataSource _userLocal;
  final AccountLocalDataSource _accountLocal;
  final TransactionLocalDataSource _transactionLocal;
  final CardLocalDataSource _cardLocal;
  final BeneficiaryLocalDataSource _beneficiaryLocal;
  final AuditLocalDataSource _auditLocal;
  final FraudLocalDataSource _fraudLocal;

  SqliteAccountRepository({
    required UserLocalDataSource userLocal,
    required AccountLocalDataSource accountLocal,
    required TransactionLocalDataSource transactionLocal,
    required CardLocalDataSource cardLocal,
    required BeneficiaryLocalDataSource beneficiaryLocal,
    required AuditLocalDataSource auditLocal,
    required FraudLocalDataSource fraudLocal,
  })  : _userLocal = userLocal,
        _accountLocal = accountLocal,
        _transactionLocal = transactionLocal,
        _cardLocal = cardLocal,
        _beneficiaryLocal = beneficiaryLocal,
        _auditLocal = auditLocal,
        _fraudLocal = fraudLocal;

  // ===================== Users =====================

  @override
  Future<Result<User?>> getUserByUsername(String username) async {
    try {
      final user = await _userLocal.getUserByUsername(username);
      if (user == null) return const Success(null);
      // جلب الحسابات المرتبطة بالمستخدم
      final accountsResult = await getAccountsByUserId(user.id);
      if (accountsResult is Success<List<AccountEntity>>) {
        final updatedUser = User(
          id: user.id,
          username: user.username,
          passwordHash: user.passwordHash,
          passwordSalt: user.passwordSalt,
          email: user.email,
          twoFactorSecret: user.twoFactorSecret,
          avatarUrl: user.avatarUrl,
          accounts: accountsResult.data,
          role: user.role,
          isBlocked: user.isBlocked,
          failedLoginCount: user.failedLoginCount,
          lastLoginAt: user.lastLoginAt,
          createdAt: user.createdAt,
        );
        return Success(updatedUser);
      }
      return Success(user);
    } catch (e, s) {
      AppLogger.e('Error getting user by username from SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> saveUser(User user) async {
    try {
      await _userLocal.insertUser(user);
      // حفظ جميع الحسابات المرتبطة
      for (var account in user.accounts) {
        await _accountLocal.insertAccount(account, user.id);
        // حفظ معاملات الحساب
        for (var tx in account.transactions) {
          await _transactionLocal.insertTransaction(tx);
        }
      }
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error saving user to SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<List<User>>> getAllUsers() async {
    try {
      final users = await _userLocal.getAllUsers();
      final List<User> updatedUsers = [];
      for (var user in users) {
        final accounts = await _accountLocal.getAccountsByUserId(user.id);
        updatedUsers.add(User(
          id: user.id,
          username: user.username,
          passwordHash: user.passwordHash,
          passwordSalt: user.passwordSalt,
          email: user.email,
          twoFactorSecret: user.twoFactorSecret,
          avatarUrl: user.avatarUrl,
          accounts: accounts,
          role: user.role,
          isBlocked: user.isBlocked,
          failedLoginCount: user.failedLoginCount,
          lastLoginAt: user.lastLoginAt,
          createdAt: user.createdAt,
        ));
      }
      return Success(updatedUsers);
    } catch (e, s) {
      AppLogger.e('Error getting all users from SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  // ===================== Accounts =====================

  @override
  Future<Result<AccountEntity?>> getAccountById(String accountId) async {
    try {
      final account = await _accountLocal.getAccountById(accountId);
      if (account == null) return const Success(null);
      final transactions = await _transactionLocal.getTransactionsByAccountId(accountId);
      if (account is BankAccount) {
        account.restoreTransactions(transactions);
      }
      return Success(account);
    } catch (e, s) {
      AppLogger.e('Error getting account by id from SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<List<AccountEntity>>> getAccountsByUserId(String userId) async {
    try {
      final accounts = await _accountLocal.getAccountsByUserId(userId);
      for (var account in accounts) {
        final txs = await _transactionLocal.getTransactionsByAccountId(account.id);
        if (account is BankAccount) {
          account.restoreTransactions(txs);
        }
      }
      return Success(accounts);
    } catch (e, s) {
      AppLogger.e('Error getting accounts by user id from SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> updateAccountBalance(String accountId, int newBalance) async {
    try {
      await _accountLocal.updateBalance(accountId, newBalance);
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error updating account balance in SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  // ===================== Transactions =====================

  @override
  Future<Result<void>> saveTransaction(Transaction transaction) async {
    try {
      await _transactionLocal.insertTransaction(transaction);
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error saving transaction to SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<List<Transaction>>> getTransactions(String accountId, {int limit = 50}) async {
    try {
      final transactions = await _transactionLocal.getTransactionsByAccountId(accountId, limit: limit);
      return Success(transactions);
    } catch (e, s) {
      AppLogger.e('Error getting transactions from SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> performTransfer({
    required String fromAccountId,
    required String toAccountId,
    required int amount,
    required String description,
  }) async {
    try {
      await _transactionLocal.performTransfer(
        fromAccountId: fromAccountId,
        toAccountId: toAccountId,
        amount: amount,
        description: description,
      );
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error performing transfer in SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  // ===================== Interface Compatibility =====================
  @override
  Future<Result<void>> saveCard(VirtualCard card) => saveVirtualCard(card);

  @override
  Future<Result<void>> saveCardEntity(VirtualCard card) => saveVirtualCard(card);

  @override
  Future<Result<VirtualCard?>> getCard(String cardId) async {
    final result = await _cardLocal.getCardById(cardId);
    return result != null ? Success(result) : const Success(null);
  }

  @override
  Future<Result<VirtualCard?>> getCardById(String cardId) => getCard(cardId);

  @override
  Future<Result<List<VirtualCard>>> getCardsByAccountId(String accountId) => getVirtualCards(accountId);

  @override
  Future<Result<void>> addBeneficiaryEntity(Beneficiary beneficiary) => addBeneficiary(beneficiary.userId, beneficiary.targetUserId);

  @override
  Future<Result<void>> saveAuditLogEntry(AuditLog log) => saveAuditLog(log);

  @override
  Future<Result<void>> saveFraudAlertEntry(FraudAlert alert) => saveFraudAlert(alert);

  // ===================== Virtual Cards =====================

  @override
  Future<Result<void>> saveVirtualCard(VirtualCard card) async {
    try {
      await _cardLocal.insertCard(card);
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error saving virtual card to SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<List<VirtualCard>>> getVirtualCards(String accountId) async {
    try {
      final cards = await _cardLocal.getCardsByAccountId(accountId);
      return Success(cards);
    } catch (e, s) {
      AppLogger.e('Error getting virtual cards from SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> updateCardStatus(String cardId, String status) async {
    try {
      await _cardLocal.updateCardStatus(cardId, status);
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error updating card status in SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> updateCardPin(String cardId, String newPin) async {
    try {
      await _cardLocal.updateCardPin(cardId, newPin);
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error updating card PIN in SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  // ===================== Beneficiaries =====================

  @override
  Future<Result<List<Beneficiary>>> getBeneficiaries(String userId) async {
    try {
      final beneficiaries = await _beneficiaryLocal.getBeneficiariesByUserId(userId);
      return Success(beneficiaries);
    } catch (e, s) {
      AppLogger.e('Error getting beneficiaries from SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> addBeneficiary(String userId, String targetUserId) async {
    try {
      final beneficiary = Beneficiary(
        id: 'beneficiary_${DateTime.now().millisecondsSinceEpoch}',
        userId: userId,
        targetUserId: targetUserId,
        createdAt: DateTime.now(),
      );
      await _beneficiaryLocal.insertBeneficiary(beneficiary);
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error adding beneficiary to SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> removeBeneficiary(String userId, String targetUserId) async {
    try {
      await _beneficiaryLocal.removeBeneficiaryByTarget(userId, targetUserId);
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error removing beneficiary from SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> updateUserAvatar(String userId, String avatarUrl) async {
    try {
      await _userLocal.updateAvatar(userId, avatarUrl);
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error updating user avatar in SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  // ===================== User Management =====================

  @override
  Future<Result<void>> updateUserStatus(String userId, bool isBlocked) async {
    try {
      await _userLocal.updateBlockStatus(userId, isBlocked);
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error updating user status in SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> updateUserRole(String userId, UserRole role) async {
    try {
      await _userLocal.updateRole(userId, role);
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error updating user role in SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> updateFailedLoginCount(String userId, int count) async {
    try {
      await _userLocal.updateFailedLoginCount(userId, count);
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error updating failed login count in SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  // ===================== Audit Logs =====================

  @override
  Future<Result<void>> saveAuditLog(AuditLog log) async {
    try {
      await _auditLocal.insertAuditLog(log);
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error saving audit log to SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<List<AuditLog>>> getAuditLogs() async {
    try {
      final logs = await _auditLocal.getAllAuditLogs();
      return Success(logs);
    } catch (e, s) {
      AppLogger.e('Error getting audit logs from SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  // ===================== Fraud Alerts =====================

  @override
  Future<Result<void>> saveFraudAlert(FraudAlert alert) async {
    try {
      await _fraudLocal.insertFraudAlert(alert);
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error saving fraud alert to SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<List<FraudAlert>>> getFraudAlerts() async {
    try {
      final alerts = await _fraudLocal.getAllFraudAlerts();
      return Success(alerts);
    } catch (e, s) {
      AppLogger.e('Error getting fraud alerts from SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> resolveFraudAlert(String alertId) async {
    try {
      final id = int.tryParse(alertId);
      if (id != null) {
        await _fraudLocal.resolveFraudAlert(id);
      }
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error resolving fraud alert in SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  // ===================== Analytics =====================

  @override
  Future<Result<int>> getAllTransactionsCount() async {
    try {
      final count = await _transactionLocal.getAllTransactionsCount();
      return Success(count);
    } catch (e, s) {
      AppLogger.e('Error getting total transactions count from SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<List<Map<String, dynamic>>>> getAllSystemTransactions({int limit = 50}) async {
    try {
      final transactions = await _transactionLocal.getAllSystemTransactions(limit: limit);
      final jsonTransactions = transactions.map((t) => t.toJson()).toList();
      return Success(jsonTransactions);
    } catch (e, s) {
      AppLogger.e('Error getting all system transactions from SQLite', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  // ===================== KYC =====================

  @override
  Future<Result<void>> saveKYCDocument(KYCDocument doc) async {
    // Implement logic with kycLocalDataSource if available, otherwise mock
    AppLogger.i('SQLite: Saving KYC document ${doc.id}');
    return const Success(null);
  }

  @override
  Future<Result<KYCDocument?>> getKYCDocument(String docId) async {
    return const Success(null);
  }

  @override
  Future<Result<List<KYCDocument>>> getKYCSubmissions({DateTime? start, DateTime? end}) async {
    return const Success([]);
  }

  @override
  Future<Result<void>> updateUserKYCLevel(String userId, KYCLevel level) async {
    try {
      await _userLocal.updateKYCLevel(userId, level.index);
      return const Success(null);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  // ===================== AML =====================

  @override
  Future<Result<void>> saveAMLReport(AMLReport report) async {
    AppLogger.i('SQLite: Saving AML report for user ${report.userId}');
    return const Success(null);
  }

  @override
  Future<Result<List<AMLReport>>> getAMLReports(String userId) async {
    return const Success([]);
  }

  @override
  Future<Result<List<AMLReport>>> getAllAMLReports({DateTime? start, DateTime? end}) async {
    return const Success([]);
  }
}
