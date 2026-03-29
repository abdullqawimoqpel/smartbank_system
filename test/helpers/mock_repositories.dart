import 'package:firebase_auth/firebase_auth.dart' as firebase;
import 'package:smartbank_system/domain/repositories/user_repository.dart';
import 'package:smartbank_system/domain/repositories/account_repository.dart';
import 'package:smartbank_system/domain/repositories/transaction_repository.dart';
import 'package:smartbank_system/domain/repositories/card_repository.dart';
import 'package:smartbank_system/domain/repositories/beneficiary_repository.dart';
import 'package:smartbank_system/domain/repositories/audit_repository.dart';
import 'package:smartbank_system/domain/repositories/fraud_repository.dart';
import 'package:smartbank_system/domain/entities/user.dart';
import 'package:smartbank_system/domain/entities/account_entity.dart';

import 'package:smartbank_system/domain/entities/transaction.dart';
import 'package:smartbank_system/domain/entities/virtual_card.dart';
import 'package:smartbank_system/domain/entities/beneficiary.dart';
import 'package:smartbank_system/domain/entities/audit_log.dart';
import 'package:smartbank_system/domain/entities/fraud_alert.dart';
import 'package:smartbank_system/core/error/result.dart';
import 'package:smartbank_system/services/firebase_auth_service.dart';

class MockUserRepository implements UserRepository {
  final Map<String, User> users = {};

  @override
  Future<Result<User?>> getUserByUsername(String username) async => Success(users[username]);
  @override
  Future<Result<void>> saveUser(User user) async { users[user.username] = user; return const Success(null); }
  @override
  Future<Result<List<User>>> getAllUsers() async => Success(users.values.toList());
  @override
  Future<Result<void>> updateUserStatus(String userId, bool isBlocked) async => const Success(null);
  @override
  Future<Result<void>> updateUserRole(String userId, UserRole role) async => const Success(null);
  @override
  Future<Result<void>> updateFailedLoginCount(String userId, int count) async => const Success(null);
  @override
  Future<Result<void>> updateUserAvatar(String userId, String avatarUrl) async => const Success(null);
}

class MockAccountRepository implements AccountRepository {
  final Map<String, AccountEntity> accounts = {};

  @override
  Future<Result<User?>> getUserByUsername(String username) async => const Success(null);
  @override
  Future<Result<void>> saveUser(User user) async => const Success(null);
  @override
  Future<Result<List<User>>> getAllUsers() async => const Success([]);

  @override
  Future<Result<AccountEntity?>> getAccountById(String accountId) async => accounts.containsKey(accountId) ? Success(accounts[accountId]!) : const Success(null);
  @override
  Future<Result<List<AccountEntity>>> getAccountsByUserId(String userId) async => Success(accounts.values.toList());
  @override
  Future<Result<void>> updateAccountBalance(String accountId, int newBalance) async => const Success(null);

  @override
  Future<Result<void>> saveTransaction(Transaction transaction) async => const Success(null);
  @override
  Future<Result<List<Transaction>>> getTransactions(String accountId, {int limit = 50}) async => const Success([]);

  @override
  Future<Result<void>> saveVirtualCard(VirtualCard card) async => const Success(null);
  @override
  Future<Result<List<VirtualCard>>> getVirtualCards(String accountId) async => const Success([]);
  @override
  Future<Result<void>> updateCardStatus(String cardId, String status) async => const Success(null);
  @override
  Future<Result<void>> updateCardPin(String cardId, String newPin) async => const Success(null);

  @override
  Future<Result<List<Beneficiary>>> getBeneficiaries(String userId) async => const Success([]);
  @override
  Future<Result<void>> addBeneficiary(String userId, String targetUserId) async => const Success(null);
  @override
  Future<Result<void>> removeBeneficiary(String userId, String targetUserId) async => const Success(null);
  @override
  Future<Result<void>> updateUserAvatar(String userId, String avatarUrl) async => const Success(null);

  @override
  Future<Result<int>> getAllTransactionsCount() async => const Success(0);
  @override
  Future<Result<List<Map<String, dynamic>>>> getAllSystemTransactions({int limit = 50}) async => const Success([]);

  @override
  Future<Result<void>> updateUserStatus(String userId, bool isBlocked) async => const Success(null);
  @override
  Future<Result<void>> updateUserRole(String userId, UserRole role) async => const Success(null);
  @override
  Future<Result<void>> updateFailedLoginCount(String userId, int count) async => const Success(null);

  @override
  Future<Result<void>> saveAuditLog(AuditLog log) async => const Success(null);
  @override
  Future<Result<List<AuditLog>>> getAuditLogs() async => const Success([]);

  @override
  Future<Result<void>> saveFraudAlert(FraudAlert alert) async => const Success(null);
  @override
  Future<Result<List<FraudAlert>>> getFraudAlerts() async => const Success([]);
  @override
  Future<Result<void>> resolveFraudAlert(String alertId) async => const Success(null);
}

class MockTransactionRepository implements TransactionRepository {
  final Map<String, List<Transaction>> transactions = {};
  @override
  Future<Result<void>> saveTransaction(Transaction transaction) async { 
    transactions.putIfAbsent(transaction.accountId, () => []); 
    transactions[transaction.accountId]!.add(transaction); 
    return const Success(null); 
  }
  @override
  Future<Result<List<Transaction>>> getTransactions(String accountId, {int limit = 50}) async => Success(transactions[accountId] ?? []);
  @override
  Future<Result<int>> getAllTransactionsCount() async => Success(0);
  @override
  Future<Result<List<Map<String, dynamic>>>> getAllSystemTransactions({int limit = 50}) async => const Success([]);
  @override
  Future<Result<void>> performTransfer({required String fromAccountId, required String toAccountId, required int amount, required String description}) async => const Success(null);
}

class MockCardRepository implements CardRepository {
  final Map<String, VirtualCard> cards = {};
  @override
  Future<Result<void>> saveCard(VirtualCard card) async { cards[card.id] = card; return const Success(null); }
  @override
  Future<Result<void>> saveCardEntity(VirtualCard card) => saveCard(card);
  @override
  Future<Result<VirtualCard?>> getCard(String cardId) async => Success(cards[cardId]);
  @override
  Future<Result<VirtualCard?>> getCardById(String cardId) => getCard(cardId);
  @override
  Future<Result<List<VirtualCard>>> getCardsByAccountId(String accountId) async => Success([]);
  @override
  Future<Result<void>> updateCardStatus(String cardId, String status) async => const Success(null);
  @override
  Future<Result<void>> updateCardPin(String cardId, String newPin) async => const Success(null);
}

class MockBeneficiaryRepository implements BeneficiaryRepository {
  @override
  Future<Result<List<Beneficiary>>> getBeneficiaries(String userId) async => const Success([]);
  @override
  Future<Result<void>> addBeneficiary(String userId, String targetUserId) async => const Success(null);
  @override
  Future<Result<void>> addBeneficiaryEntity(Beneficiary beneficiary) async => const Success(null);
  @override
  Future<Result<void>> removeBeneficiary(String userId, String targetUserId) async => const Success(null);
}

class MockAuditRepository implements AuditRepository {
  @override
  Future<Result<void>> saveAuditLog(AuditLog log) async => const Success(null);
  @override
  Future<Result<void>> saveAuditLogEntry(AuditLog log) async => const Success(null);
  @override
  Future<Result<List<AuditLog>>> getAuditLogs() async => const Success([]);
}

class MockFraudRepository implements FraudRepository {
  @override
  Future<Result<void>> saveFraudAlert(FraudAlert alert) async => const Success(null);
  @override
  Future<Result<void>> saveFraudAlertEntry(FraudAlert alert) async => const Success(null);
  @override
  Future<Result<List<FraudAlert>>> getFraudAlerts() async => const Success([]);
  @override
  Future<Result<void>> resolveFraudAlert(String alertId) async => const Success(null);
}

class MockFirebaseAuthService implements FirebaseAuthService {
  @override
  Future<String?> signUp(String email, String password) async => 'uid';
  @override
  Future<String?> signIn(String email, String password) async => 'uid';
  @override
  Future<void> signOut() async {}
  @override
  Future<bool> sendPasswordResetEmail(String email) async => true;
  @override
  Future<bool> deleteAccount() async => true;
  @override
  bool get isSignedIn => false;
  @override
  firebase.User? get currentUser => null;
  @override
  Stream<firebase.User?> get authStateChanges => const Stream.empty();
}
