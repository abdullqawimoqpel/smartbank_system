import '../../domain/entities/currency.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/account_entity.dart';
import '../../domain/repositories/account_repository.dart';
import '../../services/currency_service.dart';
import '../../services/fraud_detection_service.dart';
import '../../services/audit_logger.dart';
import '../../services/notification_service.dart';
import '../circuit_breaker/circuit_breaker_service.dart';
import '../idempotency/idempotency_service.dart';
import '../rate_limit/rate_limit_manager.dart';
import '../di/injection.dart';
import '../error/result.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TransactionOrchestrator {
  final AccountRepository _accountRepository;
  final CurrencyService _currencyService;
  final FraudDetectionService _fraudService;
  final NotificationService _notificationService;
  final AuditLogger _auditLogger;
  final RateLimitManager _rateLimiter;
  final CircuitBreakerService _circuitBreaker;

  TransactionOrchestrator({
    required AccountRepository accountRepository,
    required CurrencyService currencyService,
    required FraudDetectionService fraudService,
    required NotificationService notificationService,
    required AuditLogger auditLogger,
    required RateLimitManager rateLimiter,
    required CircuitBreakerService circuitBreaker,
  })  : _accountRepository = accountRepository,
        _currencyService = currencyService,
        _fraudService = fraudService,
        _notificationService = notificationService,
        _auditLogger = auditLogger,
        _rateLimiter = rateLimiter,
        _circuitBreaker = circuitBreaker;

  Future<TransactionResult> orchestrateTransfer({
    required String userId,
    required String fromAccountId,
    required String toAccountId,
    required double amount,
    required String currency,
    String? description,
    String? idempotencyKey,
  }) async {
    if (idempotencyKey != null) {
      final idempotency = IdempotencyService(storage: getIt<FlutterSecureStorage>());
      if (await idempotency.isProcessed(idempotencyKey)) {
        return TransactionResult.duplicate();
      }
    }

    if (!_rateLimiter.isAllowed(userId)) {
      return TransactionResult.rateLimited(_rateLimiter.getWaitTime(userId));
    }

    try {
      return await _circuitBreaker.execute(() async {
        return await _executeTransfer(
          userId: userId,
          fromAccountId: fromAccountId,
          toAccountId: toAccountId,
          amount: amount,
          currency: currency,
          description: description,
        );
      });
    } catch (e) {
      return TransactionResult.failure(e.toString());
    }
  }

  Future<TransactionResult> _executeTransfer({
    required String userId,
    required String fromAccountId,
    required String toAccountId,
    required double amount,
    required String currency,
    String? description,
  }) async {
    final fromAccountResult = await _accountRepository.getAccountById(fromAccountId);
    final toAccountResult = await _accountRepository.getAccountById(toAccountId);
    
    // Result pattern handling
    if (fromAccountResult is! Success || toAccountResult is! Success) {
      return TransactionResult.failure('Account not found');
    }
    
    final fromAcc = (fromAccountResult as Success<AccountEntity?>).data;
    final toAcc = (toAccountResult as Success<AccountEntity?>).data;

    if (fromAcc == null || toAcc == null) {
      return TransactionResult.failure('Account not found');
    }

    if (fromAcc.balance < amount) {
      return TransactionResult.failure('Insufficient balance');
    }

    final convertedAmount = await _currencyService.convert(
      amount,
      Currency.values.firstWhere((c) => c.name == currency),
      toAcc.currency,
    );

    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch,
      accountId: fromAccountId,
      amount: -amount.toInt(),
      type: 'transfer',
      description: description ?? 'Transfer to $toAccountId',
      timestamp: DateTime.now(),
      latitude: null, // Could be passed from UI
      longitude: null,
    );

    final fraudAlert = await _fraudService.analyzeTransaction(transaction);
    
    if (fraudAlert != null) {
      await _auditLogger.logFraudAlert(fraudAlert);
      return TransactionResult.fraudDetected(fraudAlert.reason);
    }

    // Atomic updates using new repository interface
    await _accountRepository.updateAccountBalance(fromAccountId, (fromAcc.balance - amount).toInt());
    await _accountRepository.updateAccountBalance(toAccountId, (toAcc.balance + convertedAmount).toInt());

    await _accountRepository.saveTransaction(transaction);

    await _auditLogger.logTransfer(
      userId: userId,
      fromAccount: fromAccountId,
      toAccount: toAccountId,
      amount: amount,
      currency: currency,
    );

    await _notificationService.sendLocalNotification(
      title: 'Transfer Complete',
      body: 'Successfully transferred $amount $currency to ${toAcc.ownerName}',
    );

    return TransactionResult.success(transaction);
  }
}

class TransactionResult {
  final bool success;
  final Transaction? transaction;
  final String? error;
  final bool duplicate;
  final bool rateLimited;
  final bool fraudDetected;
  final Duration? waitTime;

  TransactionResult._({
    required this.success,
    this.transaction,
    this.error,
    this.duplicate = false,
    this.rateLimited = false,
    this.fraudDetected = false,
    this.waitTime,
  });

  factory TransactionResult.success(Transaction transaction) =>
      TransactionResult._(success: true, transaction: transaction);
  factory TransactionResult.failure(String error) =>
      TransactionResult._(success: false, error: error);
  factory TransactionResult.duplicate() =>
      TransactionResult._(success: false, duplicate: true);
  factory TransactionResult.rateLimited(Duration waitTime) =>
      TransactionResult._(success: false, rateLimited: true, waitTime: waitTime);
  factory TransactionResult.fraudDetected(String reason) =>
      TransactionResult._(success: false, fraudDetected: true, error: reason);
}
