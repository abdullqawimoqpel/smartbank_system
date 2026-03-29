//import 'package:flutter/material.dart';
//import 'dart:math';
//import '../../domain/entities/virtual_card.dart';
//import '../../domain/repositories/card_repository.dart';
//import '../../core/di/injection.dart';
//import '../../core/error/result.dart';
//
//class CardProvider extends ChangeNotifier {
//  final CardRepository _repository = getIt<CardRepository>();
//  List<VirtualCard> _cards = [];
//  bool _isLoading = false;
//  String? _error;
//
//  CardProvider();
//
//  List<VirtualCard> get cards => List.unmodifiable(_cards);
//  bool get isLoading => _isLoading;
//  String? get error => _error;
//
//  Future<void> loadCards(String accountId, String userId) async {
//    _setLoading(true);
//    _clearError();
//    try {
//      final res = await _repository.getCardsByAccountId(accountId);
//      if (res is Success<List<VirtualCard>>) {
//        _cards = res.data;
//      } else {
//        _setError((res as Failure).message);
//      }
//    } catch (e) {
//      _setError(e.toString());
//    } finally {
//      _setLoading(false);
//      notifyListeners();
//    }
//  }
//
//  Future<bool> createCard({
//    required String accountId,
//    required String accountOwnerName,
//    required String userId,
//  }) async {
//    _setLoading(true);
//    try {
//      final newCard = VirtualCard(
//        id: 'card_${DateTime.now().millisecondsSinceEpoch}',
//        accountId: accountId,
//        cardNumber: _generateCardNumber(),
//        cvv: _generateCVV(),
//        expiryDate: _generateExpiryDate(),
//        cardHolderName: accountOwnerName.toUpperCase(),
//        status: 'active',
//        colorIndex: Random().nextInt(5),
//        pin: '1234',
//        createdAt: DateTime.now(),
//      );
//
//      final res = await _repository.saveCard(newCard);
//      if (res is Success) {
//        await loadCards(accountId, userId);
//        return true;
//      } else {
//        _setError((res as Failure).message);
//        return false;
//      }
//    } catch (e) {
//      _setError(e.toString());
//      return false;
//    } finally {
//      _setLoading(false);
//    }
//  }
//
//  Future<bool> toggleFreeze(String cardId) async {
//    try {
//      final index = _cards.indexWhere((c) => c.id == cardId);
//      if (index == -1) return false;
//
//      final newStatus = _cards[index].isActive ? 'frozen' : 'active';
//
//      final res = await _repository.updateCardStatus(cardId, newStatus);
//      if (res is Success) {
//        _cards[index] = _cards[index].copyWith(status: newStatus);
//        notifyListeners();
//        return true;
//      }
//      return false;
//    } catch (e) {
//      _setError(e.toString());
//      return false;
//    }
//  }
//
//  Future<bool> updatePin(String cardId, String newPin) async {
//    if (newPin.length != 4) return false;
//    try {
//      final res = await _repository.updateCardPin(cardId, newPin);
//      if (res is Success) {
//        final index = _cards.indexWhere((c) => c.id == cardId);
//        if (index != -1) {
//           _cards[index] = _cards[index].copyWith(pin: newPin);
//           notifyListeners();
//        }
//        return true;
//      }
//      return false;
//    } catch (e) {
//      _setError(e.toString());
//      return false;
//    }
//  }
//
//  String _generateCardNumber() {
//    final rand = Random();
//    String digits = '4';
//    for (int i = 0; i < 15; i++) {
//      digits += rand.nextInt(10).toString();
//    }
//    return digits;
//  }
//
//  String _generateCVV() {
//    final rand = Random();
//    return (rand.nextInt(900) + 100).toString();
//  }
//
//  String _generateExpiryDate() {
//    final now = DateTime.now();
//    final year = (now.year + 4).toString().substring(2);
//    final month = now.month.toString().padLeft(2, '0');
//    return '$month/$year';
//  }
//
//  void _setLoading(bool value) {
//    _isLoading = value;
//    notifyListeners();
//  }
//
//  void _setError(String message) {
//    _error = message;
//    notifyListeners();
//  }
//
//  void _clearError() {
//    _error = null;
//  }
//}


import 'package:flutter/material.dart';
import '../../core/error/result.dart';
import '../../data/repositories/hybrid_account_repository.dart';
import '../../domain/entities/virtual_card.dart';
import '../../core/utils/encryption.dart';

/// مزود حالة البطاقات الافتراضية
class CardProvider extends ChangeNotifier {
  final HybridAccountRepository _repository;

  List<VirtualCard> _cards = [];
  bool _isLoading = false;
  String? _error;
  VirtualCard? _selectedCard;

  CardProvider({required HybridAccountRepository repository})
      : _repository = repository;

  List<VirtualCard> get cards => _cards;
  bool get isLoading => _isLoading;
  String? get error => _error;
  VirtualCard? get selectedCard => _selectedCard;

  /// تحميل بطاقات حساب معين
  Future<void> loadCards(String accountId) async {
    _setLoading(true);
    _clearError();

    final result = await _repository.getVirtualCards(accountId);
    if (result is Success) {
      final encryptionKey = await EncryptionService.getEncryptionKey(accountId);
      if (encryptionKey != null) {
        _cards = (result.data as List<VirtualCard>).map((card) {
          return card.copyWith(
            cardNumber: EncryptionService.decryptStatic(card.cardNumber, encryptionKey),
            cvv: EncryptionService.decryptStatic(card.cvv, encryptionKey),
            pin: EncryptionService.decryptStatic(card.pin, encryptionKey),
          );
        }).toList();
      } else {
        _cards = result.data;
      }
    } else {
      _error = (result as Failure).message;
    }
    _setLoading(false);
  }

  /// إنشاء بطاقة جديدة (مع تشفير البيانات)
  Future<bool> createCard(VirtualCard card) async {
    _setLoading(true);
    _clearError();

    try {
      final encryptionKey =
          await EncryptionService.getEncryptionKey(card.accountId) ??
              EncryptionService.generateSalt();
      if (await EncryptionService.getEncryptionKey(card.accountId) == null) {
        await EncryptionService.storeEncryptionKey(
            card.accountId, encryptionKey);
      }

      final encryptedCard = card.copyWith(
        cardNumber: EncryptionService.encryptStatic(card.cardNumber, encryptionKey),
        cvv: EncryptionService.encryptStatic(card.cvv, encryptionKey),
        pin: EncryptionService.encryptStatic(card.pin, encryptionKey),
      );

      final result = await _repository.saveVirtualCard(encryptedCard);
      if (result is Success) {
        await loadCards(card.accountId);
        return true;
      } else {
        _error = (result as Failure).message;
        return false;
      }
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// تحديث حالة البطاقة (تجميد/تفعيل)
  Future<bool> updateCardStatus(String cardId, String status) async {
    _setLoading(true);
    _clearError();

    final result = await _repository.updateCardStatus(cardId, status);
    if (result is Success) {
      final index = _cards.indexWhere((c) => c.id == cardId);
      if (index != -1) {
        _cards[index] = _cards[index].copyWith(status: status);
      }
      _setLoading(false);
      return true;
    } else {
      _error = (result as Failure).message;
      _setLoading(false);
      return false;
    }
  }

  /// تحديث PIN البطاقة
  Future<bool> updateCardPin(String cardId, String newPin) async {
    _setLoading(true);
    _clearError();

    final card = _cards.firstWhere((c) => c.id == cardId);
    final encryptionKey =
        await EncryptionService.getEncryptionKey(card.accountId);
    if (encryptionKey == null) {
      _error = 'Encryption key not found';
      _setLoading(false);
      return false;
    }
    final encryptedPin = EncryptionService.encryptStatic(newPin, encryptionKey);
    final result = await _repository.updateCardPin(cardId, encryptedPin);
    if (result is Success) {
      final index = _cards.indexWhere((c) => c.id == cardId);
      if (index != -1) {
        _cards[index] = _cards[index].copyWith(pin: newPin);
      }
      _setLoading(false);
      return true;
    } else {
      _error = (result as Failure).message;
      _setLoading(false);
      return false;
    }
  }

  void selectCard(VirtualCard card) {
    _selectedCard = card;
    notifyListeners();
  }

  void clearSelection() {
    _selectedCard = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }
}
