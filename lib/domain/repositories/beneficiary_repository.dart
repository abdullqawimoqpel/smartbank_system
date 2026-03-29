import '../entities/beneficiary.dart';
import '../../core/error/result.dart';

abstract class BeneficiaryRepository {
  Future<Result<List<Beneficiary>>> getBeneficiaries(String userId);
  Future<Result<void>> addBeneficiary(String userId, String targetUserId);
  Future<Result<void>> addBeneficiaryEntity(Beneficiary beneficiary);
  Future<Result<void>> removeBeneficiary(String userId, String targetUserId);
}
