import '../entities/audit_log.dart';
import '../../core/error/result.dart';

abstract class AuditRepository {
  Future<Result<void>> saveAuditLog(AuditLog log);
  Future<Result<void>> saveAuditLogEntry(AuditLog log);
  Future<Result<List<AuditLog>>> getAuditLogs();
}
