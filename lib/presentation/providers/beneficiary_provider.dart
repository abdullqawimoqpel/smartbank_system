import 'package:flutter/material.dart';
import '../../domain/entities/beneficiary.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/beneficiary_repository.dart';
import '../../domain/repositories/user_repository.dart';
import '../../core/di/injection.dart';
import '../../core/error/result.dart';

class BeneficiaryProvider extends ChangeNotifier {
  final BeneficiaryRepository _repository = getIt<BeneficiaryRepository>();
  final UserRepository _userRepo = getIt<UserRepository>();

  List<Beneficiary> _beneficiaries = [];
  Map<String, User> _allUsers = {}; 
  bool _isLoading = false;

  BeneficiaryProvider();

  List<Beneficiary> get beneficiaries => _beneficiaries;
  bool get isLoading => _isLoading;

  Future<void> loadBeneficiaries(String userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await _repository.getBeneficiaries(userId);
      if (res is Success) {
         _beneficiaries = res.data;
      }
      
      final usersRes = await _userRepo.getAllUsers();
      if (usersRes is Success) {
         _allUsers = {for (var u in usersRes.data) u.id: u};
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  User? getBeneficiaryUser(String targetUserId) {
    return _allUsers[targetUserId];
  }

  Future<Result<void>> addBeneficiary(String userId, String targetUserId) async {
    final result = await _repository.addBeneficiary(userId, targetUserId);
    if (result is Success) {
      await loadBeneficiaries(userId);
    }
    return result;
  }

  Future<Result<void>> removeBeneficiary(String userId, String targetUserId) async {
    final result = await _repository.removeBeneficiary(userId, targetUserId);
    if (result is Success) {
      await loadBeneficiaries(userId);
    }
    return result;
  }

  bool isBeneficiary(String targetUserId) {
    return _beneficiaries.any((b) => b.targetUserId == targetUserId);
  }

  Future<Result<void>> updateAvatar(String userId, String avatarUrl) async {
    return await _userRepo.updateUserAvatar(userId, avatarUrl);
  }
}
