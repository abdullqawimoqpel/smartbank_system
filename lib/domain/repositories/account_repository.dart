import '../entities/account_entity.dart';
import '../entities/user.dart';
import '../entities/virtual_card.dart';
import '../entities/beneficiary.dart';
import '../entities/audit_log.dart';
import '../entities/fraud_alert.dart';
import '../entities/transaction.dart';
import '../../core/error/result.dart';

abstract class AccountRepository {
  // ===================== Users =====================
  Future<Result<User?>> getUserByUsername(String username);
  Future<Result<void>> saveUser(User user);
  Future<Result<List<User>>> getAllUsers();

  // ===================== Accounts =====================
  Future<Result<AccountEntity?>> getAccountById(String accountId);
  Future<Result<List<AccountEntity>>> getAccountsByUserId(String userId);
  Future<Result<void>> updateAccountBalance(String accountId, int newBalance);

  // ===================== Transactions =====================
  Future<Result<void>> saveTransaction(Transaction transaction);
  Future<Result<List<Transaction>>> getTransactions(String accountId, {int limit = 50});

  // ===================== Virtual Cards =====================
  Future<Result<void>> saveVirtualCard(VirtualCard card);
  Future<Result<List<VirtualCard>>> getVirtualCards(String accountId);
  Future<Result<void>> updateCardStatus(String cardId, String status);
  Future<Result<void>> updateCardPin(String cardId, String newPin);

  // ===================== Beneficiaries =====================
  Future<Result<List<Beneficiary>>> getBeneficiaries(String userId);
  Future<Result<void>> addBeneficiary(String userId, String targetUserId);
  Future<Result<void>> removeBeneficiary(String userId, String targetUserId);
  Future<Result<void>> updateUserAvatar(String userId, String avatarUrl);

  // ===================== Analytics =====================
  Future<Result<int>> getAllTransactionsCount();
  Future<Result<List<Map<String, dynamic>>>> getAllSystemTransactions({int limit = 50});

  // ===================== User Management =====================
  Future<Result<void>> updateUserStatus(String userId, bool isBlocked);
  Future<Result<void>> updateUserRole(String userId, UserRole role);
  Future<Result<void>> updateFailedLoginCount(String userId, int count);

  // ===================== Audit Logs =====================
  Future<Result<void>> saveAuditLog(AuditLog log);
  Future<Result<List<AuditLog>>> getAuditLogs();

  // ===================== Fraud Alerts =====================
  Future<Result<void>> saveFraudAlert(FraudAlert alert);
  Future<Result<List<FraudAlert>>> getFraudAlerts();
  Future<Result<void>> resolveFraudAlert(String alertId);
}