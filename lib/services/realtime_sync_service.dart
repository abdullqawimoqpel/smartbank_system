import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../domain/entities/user.dart';
import '../domain/entities/virtual_card.dart';
import '../domain/entities/beneficiary.dart';
import '../domain/entities/audit_log.dart';
import '../domain/entities/fraud_alert.dart';
import '../domain/repositories/user_repository.dart';
import '../domain/repositories/account_repository.dart';
import '../domain/repositories/transaction_repository.dart';
import '../domain/repositories/card_repository.dart';
import '../domain/repositories/beneficiary_repository.dart';
import '../domain/repositories/audit_repository.dart';
import '../domain/repositories/fraud_repository.dart';
import '../core/error/result.dart';

class RealtimeSyncService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  final UserRepository _userRepo;
  final AccountRepository _accountRepo;
  final TransactionRepository _transactionRepo;
  final CardRepository _cardRepo;
  final BeneficiaryRepository _beneficiaryRepo;
  final AuditRepository _auditRepo;
  final FraudRepository _fraudRepo;

  final List<StreamSubscription> _subscriptions = [];
  String? _activeUserId;
  bool _isListening = false;

  RealtimeSyncService({
    required UserRepository userRepo,
    required AccountRepository accountRepo,
    required TransactionRepository transactionRepo,
    required CardRepository cardRepo,
    required BeneficiaryRepository beneficiaryRepo,
    required AuditRepository auditRepo,
    required FraudRepository fraudRepo,
  })  : _userRepo = userRepo,
        _accountRepo = accountRepo,
        _transactionRepo = transactionRepo,
        _cardRepo = cardRepo,
        _beneficiaryRepo = beneficiaryRepo,
        _auditRepo = auditRepo,
        _fraudRepo = fraudRepo;

  bool get isListening => _isListening;

  void startListening(String userId) {
    if (_activeUserId == userId && _isListening) return;
    stopListening();

    _activeUserId = userId;
    _isListening = true;

    _listenToUserAccounts(userId);
    _listenToBeneficiaries(userId);
    
    debugPrint('RealtimeSyncService: Started listening for user $userId');
    notifyListeners();
  }

  void _listenToUserAccounts(String userId) {
    final sub = _firestore
        .collection('accounts')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .listen((snapshot) async {
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final balance = data['balance'] as int;
        await _accountRepo.updateAccountBalance(doc.id, balance);
      }
      notifyListeners();
    });
    _subscriptions.add(sub);
  }

  void _listenToBeneficiaries(String userId) {
    final sub = _firestore
        .collection('beneficiaries')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .listen((snapshot) {
      // Logic to sync beneficiaries locally if needed
      // Currently our repos handle this on demand
      notifyListeners();
    });
    _subscriptions.add(sub);
  }

  void stopListening() {
    for (var sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
    _activeUserId = null;
    _isListening = false;
    notifyListeners();
  }

  @override
  void dispose() {
    stopListening();
    super.dispose();
  }
}
