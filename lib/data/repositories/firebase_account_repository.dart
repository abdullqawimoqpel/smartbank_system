import '../../../core/error/result.dart';
import '../../../core/utils/logger.dart';
import '../../../core/utils/encryption.dart';
import '../../../domain/entities/account_entity.dart';
import '../../../domain/entities/bank_account.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/entities/virtual_card.dart';
import '../../../domain/entities/beneficiary.dart';
import '../../../domain/entities/audit_log.dart';
import '../../../domain/entities/fraud_alert.dart';
import '../../../domain/entities/transaction.dart';
import '../../../domain/entities/currency.dart';
import '../../../domain/entities/savings_account.dart';
import '../../../domain/repositories/account_repository.dart';
import '../../../domain/repositories/kyc_repository.dart';
import '../../../domain/repositories/aml_repository.dart';

import '../../../domain/entities/kyc_document.dart';
import '../../../domain/entities/aml_report.dart';
import '../datasources/remote/firebase_remote_datasource.dart';

/// تنفيذ المستودع باستخدام Firebase Firestore عبر المصدر البعيد.
class FirebaseAccountRepository implements 
    AccountRepository,
    KYCRepository,
    AMLRepository {
  final FirebaseRemoteDataSource _remoteDataSource;

  FirebaseAccountRepository({FirebaseRemoteDataSource? remoteDataSource})
      : _remoteDataSource = remoteDataSource ?? FirebaseRemoteDataSource();

  // ===================== Users =====================

  @override
  Future<Result<User?>> getUserByUsername(String username) async {
    try {
      final data = await _remoteDataSource.getUserByUsername(username);
      if (data == null) return const Success(null);

      // جلب الحسابات المرتبطة
      final accounts = await _getAccountsFromData(data['id']);
      final user = _mapUserFromData(data, accounts);
      return Success(user);
    } catch (e, s) {
      AppLogger.e('Error getting user by username from Firebase', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> saveUser(User user) async {
    try {
      final userData = user.toJson();
      await _remoteDataSource.saveUser(userData);

      // حفظ الحسابات
      for (var account in user.accounts) {
        final accountData = _accountToMap(account, user.id);
        await _remoteDataSource.saveAccount(accountData);
        // حفظ المعاملات
        for (var tx in account.transactions) {
          final txData = tx.toJson();
          await _remoteDataSource.saveTransaction(txData);
        }
      }
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error saving user to Firebase', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<List<User>>> getAllUsers() async {
    try {
      final usersData = await _remoteDataSource.getAllUsers();
      final List<User> users = [];

      for (var userData in usersData) {
        final accounts = await _getAccountsFromData(userData['id']);
        users.add(_mapUserFromData(userData, accounts));
      }
      return Success(users);
    } catch (e, s) {
      AppLogger.e('Error getting all users from Firebase', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  // ===================== Accounts =====================

  @override
  Future<Result<AccountEntity?>> getAccountById(String accountId) async {
    try {
      final data = await _remoteDataSource.getAccountById(accountId);
      if (data == null) return const Success(null);

      final account = _mapAccountFromData(data);
      if (account != null) {
        final transactions = await getTransactions(accountId);
        if (transactions is Success && account is BankAccount) {
          account.restoreTransactions(transactions.data);
        }
      }
      return Success(account);
    } catch (e, s) {
      AppLogger.e('Error getting account from Firebase', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<List<AccountEntity>>> getAccountsByUserId(String userId) async {
    try {
      final accountsData = await _remoteDataSource.getAccountsByUserId(userId);
      final List<AccountEntity> accounts = [];
      for (var data in accountsData) {
        final account = _mapAccountFromData(data);
        if (account != null) accounts.add(account);
      }
      return Success(accounts);
    } catch (e, s) {
      AppLogger.e('Error getting accounts by user from Firebase', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> updateAccountBalance(String accountId, int newBalance) async {
    try {
      await _remoteDataSource.updateAccountBalance(accountId, newBalance);
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error updating account balance in Firebase', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  // ===================== Transactions =====================

  @override
  Future<Result<void>> saveTransaction(Transaction transaction) async {
    try {
      final txData = transaction.toJson();
      await _remoteDataSource.saveTransaction(txData);
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error saving transaction to Firebase', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<List<Transaction>>> getTransactions(String accountId, {int limit = 50}) async {
    try {
      final txDataList = await _remoteDataSource.getTransactionsByAccountId(accountId, limit: limit);
      final transactions = txDataList.map((data) => Transaction.fromJson(data)).toList();
      return Success(transactions);
    } catch (e, s) {
      AppLogger.e('Error getting transactions from Firebase', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  // ===================== Virtual Cards =====================

  @override
  Future<Result<void>> saveVirtualCard(VirtualCard card) async {
    try {
      final cardData = card.toJson();
      await _remoteDataSource.saveVirtualCard(cardData);
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error saving virtual card to Firebase', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<List<VirtualCard>>> getVirtualCards(String accountId) async {
    try {
      final cardsData = await _remoteDataSource.getVirtualCardsByAccountId(accountId);
      final cards = cardsData.map((data) => VirtualCard.fromJson(data)).toList();
      return Success(cards);
    } catch (e, s) {
      AppLogger.e('Error getting virtual cards from Firebase', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> updateCardStatus(String cardId, String status) async {
    try {
      await _remoteDataSource.updateCardStatus(cardId, status);
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error updating card status in Firebase', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> updateCardPin(String cardId, String newPin) async {
    try {
      // تشفير PIN قبل الإرسال
      final cardData = await _remoteDataSource.getVirtualCardById(cardId);
      if (cardData == null) return const Failure('Card not found');
      final accountId = cardData['accountId'];
      final encryptionKey = await EncryptionService.getEncryptionKey(accountId);
      if (encryptionKey == null) return const Failure('Encryption key not found');
      final encryptedPin = EncryptionService.encryptStatic(newPin, encryptionKey);
      await _remoteDataSource.updateCardPin(cardId, encryptedPin);
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error updating card PIN in Firebase', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  // ===================== Beneficiaries =====================

  @override
  Future<Result<List<Beneficiary>>> getBeneficiaries(String userId) async {
    try {
      final data = await _remoteDataSource.getBeneficiariesByUserId(userId);
      final beneficiaries = data.map((b) => Beneficiary.fromJson(b)).toList();
      return Success(beneficiaries);
    } catch (e, s) {
      AppLogger.e('Error getting beneficiaries from Firebase', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> addBeneficiary(String userId, String targetUserId) async {
    try {
      final beneficiary = Beneficiary(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,
        targetUserId: targetUserId,
        createdAt: DateTime.now(),
      );
      await _remoteDataSource.addBeneficiary(beneficiary.toJson());
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error adding beneficiary to Firebase', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> removeBeneficiary(String userId, String targetUserId) async {
    try {
      await _remoteDataSource.removeBeneficiary(userId, targetUserId);
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error removing beneficiary from Firebase', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> updateUserAvatar(String userId, String avatarUrl) async {
    try {
      await _remoteDataSource.updateUser(userId, {'avatarUrl': avatarUrl});
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error updating user avatar in Firebase', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  // ===================== User Management =====================

  @override
  Future<Result<void>> updateUserStatus(String userId, bool isBlocked) async {
    try {
      await _remoteDataSource.updateUser(userId, {'isBlocked': isBlocked});
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error updating user status in Firebase', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> updateUserRole(String userId, UserRole role) async {
    try {
      await _remoteDataSource.updateUser(userId, {'role': role.index});
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error updating user role in Firebase', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> updateFailedLoginCount(String userId, int count) async {
    try {
      await _remoteDataSource.updateUser(userId, {'failedLoginCount': count});
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error updating failed login count in Firebase', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  // ===================== Audit Logs =====================

  @override
  Future<Result<void>> saveAuditLog(AuditLog log) async {
    try {
      await _remoteDataSource.saveAuditLog(log.toJson());
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error saving audit log to Firebase', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<List<AuditLog>>> getAuditLogs() async {
    try {
      final data = await _remoteDataSource.getAuditLogs();
      final logs = data.map((d) => AuditLog.fromJson(d)).toList();
      return Success(logs);
    } catch (e, s) {
      AppLogger.e('Error getting audit logs from Firebase', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  // ===================== Fraud Alerts =====================

  @override
  Future<Result<void>> saveFraudAlert(FraudAlert alert) async {
    try {
      await _remoteDataSource.saveFraudAlert(alert.toJson());
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error saving fraud alert to Firebase', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<List<FraudAlert>>> getFraudAlerts() async {
    try {
      final data = await _remoteDataSource.getFraudAlerts();
      final alerts = data.map((d) => FraudAlert.fromJson(d)).toList();
      return Success(alerts);
    } catch (e, s) {
      AppLogger.e('Error getting fraud alerts from Firebase', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> resolveFraudAlert(String alertId) async {
    try {
      await _remoteDataSource.resolveFraudAlert(alertId);
      return const Success(null);
    } catch (e, s) {
      AppLogger.e('Error resolving fraud alert in Firebase', error: e, stackTrace: s);
      return Failure(e.toString());
    }
  }

  // ===================== Analytics =====================

  @override
  Future<Result<int>> getAllTransactionsCount() async {
    // Note: Firestore doesn't provide efficient count for large collections 
    // without a separate counter or Cloud Function. Returning 0 for now
    // as it's a minor UI detail.
    return const Success(0);
  }

  @override
  Future<Result<List<Map<String, dynamic>>>> getAllSystemTransactions({int limit = 50}) async {
    try {
      final transactions = await _remoteDataSource.getAllTransactions(limit: limit);
      return Success(transactions);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  // ===================== KYC =====================

  @override
  Future<Result<void>> saveKYCDocument(KYCDocument doc) async {
    try {
      await _remoteDataSource.saveKYCDocument(doc.toJson());
      return const Success(null);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<KYCDocument?>> getKYCDocument(String docId) async {
    try {
      final data = await _remoteDataSource.getKYCDocument(docId);
      if (data == null) return const Success(null);
      return Success(KYCDocument.fromJson(data));
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<List<KYCDocument>>> getKYCSubmissions({DateTime? start, DateTime? end}) async {
    try {
      final data = await _remoteDataSource.getKYCSubmissions(start: start, end: end);
      return Success(data.map((d) => KYCDocument.fromJson(d)).toList());
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<void>> updateUserKYCLevel(String userId, KYCLevel level) async {
    try {
      await _remoteDataSource.updateUser(userId, {'kycLevel': level.index});
      return const Success(null);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  // ===================== AML =====================

  @override
  Future<Result<void>> saveAMLReport(AMLReport report) async {
    try {
      await _remoteDataSource.saveAMLReport(report.toJson());
      return const Success(null);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<List<AMLReport>>> getAMLReports(String userId) async {
    try {
      final data = await _remoteDataSource.getAMLReportsByUserId(userId);
      return Success(data.map((d) => AMLReport.fromJson(d)).toList());
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<List<AMLReport>>> getAllAMLReports({DateTime? start, DateTime? end}) async {
    try {
      final data = await _remoteDataSource.getAllAMLReports(start: start, end: end);
      return Success(data.map((d) => AMLReport.fromJson(d)).toList());
    } catch (e) {
      return Failure(e.toString());
    }
  }

  // ===================== Helper Methods =====================

  Future<List<AccountEntity>> _getAccountsFromData(String userId) async {
    final accountsData = await _remoteDataSource.getAccountsByUserId(userId);
    final List<AccountEntity> accounts = [];
    for (var data in accountsData) {
      final account = _mapAccountFromData(data);
      if (account != null) accounts.add(account);
    }
    return accounts;
  }

  User _mapUserFromData(Map<String, dynamic> data, List<AccountEntity> accounts) {
    return User(
      id: data['id'],
      username: data['username'],
      passwordHash: data['passwordHash'],
      passwordSalt: data['passwordSalt'] ?? '',
      email: data['email'],
      twoFactorSecret: data['twoFactorSecret'],
      avatarUrl: data['avatarUrl'],
      accounts: accounts,
      role: UserRole.values[data['role'] ?? 2],
      isBlocked: data['isBlocked'] == true,
      failedLoginCount: data['failedLoginCount'] ?? 0,
      lastLoginAt: data['lastLoginAt'] != null ? DateTime.parse(data['lastLoginAt']) : null,
      createdAt: data['createdAt'] != null ? DateTime.parse(data['createdAt']) : DateTime.now(),
    );
  }

  AccountEntity? _mapAccountFromData(Map<String, dynamic> data) {
    final currency = Currency.values.firstWhere(
      (c) => c.name == data['currency'],
      orElse: () => Currency.USD,
    );
    if (data['accountType'] == 'savings') {
      return SavingsAccount(
        id: data['id'],
        ownerName: data['ownerName'],
        currency: currency,
        createdAt: DateTime.parse(data['createdAt']),
        balance: data['balance'],
        interestRate: (data['interestRate'] as num?)?.toDouble() ?? 0.0,
      );
    } else {
      return BankAccount(
        id: data['id'],
        ownerName: data['ownerName'],
        currency: currency,
        createdAt: DateTime.parse(data['createdAt']),
        balance: data['balance'],
      );
    }
  }

  Map<String, dynamic> _accountToMap(AccountEntity account, String userId) {
    return {
      'id': account.id,
      'userId': userId,
      'ownerName': account.ownerName,
      'currency': account.currency.name,
      'createdAt': account.createdAt.toIso8601String(),
      'balance': account.balance,
      'accountType': account is SavingsAccount ? 'savings' : 'checking',
      'interestRate': account is SavingsAccount ? account.interestRate : 0.0,
    };
  }
}
