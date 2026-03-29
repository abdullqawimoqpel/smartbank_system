import '../entities/kyc_document.dart';
import '../../core/error/result.dart';

abstract class KYCRepository {
  Future<Result<void>> saveKYCDocument(KYCDocument doc);
  Future<Result<KYCDocument?>> getKYCDocument(String docId);
  Future<Result<List<KYCDocument>>> getKYCSubmissions({DateTime? start, DateTime? end});
  Future<Result<void>> updateUserKYCLevel(String userId, KYCLevel level);
}
