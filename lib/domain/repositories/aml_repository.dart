import '../entities/aml_report.dart';
import '../../core/error/result.dart';

abstract class AMLRepository {
  Future<Result<void>> saveAMLReport(AMLReport report);
  Future<Result<List<AMLReport>>> getAMLReports(String userId);
  Future<Result<List<AMLReport>>> getAllAMLReports({DateTime? start, DateTime? end});
}
