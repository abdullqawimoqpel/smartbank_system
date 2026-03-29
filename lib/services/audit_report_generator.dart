import 'dart:convert';
import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import '../core/error/result.dart';
import '../domain/entities/audit_log.dart';
import '../domain/repositories/account_repository.dart';
import 'export_service.dart';
import '../core/utils/logger.dart';
import '../domain/entities/user.dart';

/// خدمة توليد تقارير التدقيق للمسؤولين
class AuditReportGenerator {
  final AccountRepository _auditRepository;
  final ExportService _exportService;

  AuditReportGenerator({
    required AccountRepository auditRepository,
    required ExportService exportService,
  })  : _auditRepository = auditRepository,
        _exportService = exportService;

  Future<String?> generateAuditReport({
    required DateTime startDate,
    required DateTime endDate,
    String? userId,
    AuditAction? action,
    String format = 'pdf',
  }) async {
    final logs = await _getAuditLogs(startDate, endDate, userId, action);
    if (format == 'pdf') {
      return await _generatePdfReport(logs, startDate, endDate);
    } else {
      return await _generateExcelReport(logs, startDate, endDate);
    }
  }

  Future<List<AuditLog>> _getAuditLogs(
    DateTime startDate,
    DateTime endDate,
    String? userId,
    AuditAction? action,
  ) async {
    final result = await _auditRepository.getAuditLogs();
    if (result is Success) {
      return result.data.where((log) {
        if (log.timestamp.isBefore(startDate) || log.timestamp.isAfter(endDate))
          return false;
        if (userId != null && log.userId != userId) return false;
        if (action != null && log.action != action) return false;
        return true;
      }).toList();
    }
    return [];
  }

  Future<String?> _generatePdfReport(
    List<AuditLog> logs,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Column(
          children: [
            pw.Text('Audit Report', style: pw.TextStyle(fontSize: 24)),
            pw.Text(
                'Period: ${startDate.toIso8601String()} - ${endDate.toIso8601String()}'),
            pw.SizedBox(height: 20),
            pw.TableHelper.fromTextArray(
              headers: const ['Time', 'User', 'Action', 'Details', 'IP'],
              data: logs
                  .map((log) => [
                        log.timestamp.toIso8601String(),
                        log.userId,
                        log.action.toString(),
                        jsonEncode(log.details),
                        log.ipAddress,
                      ])
                  .toList(),
            ),
          ],
        ),
      ),
    );
    final output = await getTemporaryDirectory();
    final file = File(
        '${output.path}/audit_report_${DateTime.now().millisecondsSinceEpoch}.pdf');
    await file.writeAsBytes(await pdf.save());
    return file.path;
  }

  Future<String?> _generateExcelReport(
    List<AuditLog> logs,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final excel = Excel.createExcel();
    final sheet = excel['Audit Logs'];
    sheet.appendRow([
      TextCellValue('Timestamp'),
      TextCellValue('User ID'),
      TextCellValue('Action'),
      TextCellValue('Details'),
      TextCellValue('IP Address'),
      TextCellValue('Admin ID')
    ]);
    for (var log in logs) {
      sheet.appendRow([
        TextCellValue(log.timestamp.toIso8601String()),
        TextCellValue(log.userId),
        TextCellValue(log.action.toString()),
        TextCellValue(jsonEncode(log.details)),
        TextCellValue(log.ipAddress),
        TextCellValue(log.adminId ?? ''),
      ]);
    }
    final output = await getTemporaryDirectory();
    final file = File(
        '${output.path}/audit_report_${DateTime.now().millisecondsSinceEpoch}.xlsx');
    final bytes = excel.encode();
    if (bytes != null) {
      await file.writeAsBytes(bytes);
      return file.path;
    }
    return null;
  }

  Future<File> generateUserBalancesPDF(List<User> users) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Column(
          children: [
            pw.Text('User Balances Report', style: pw.TextStyle(fontSize: 24)),
            pw.SizedBox(height: 20),
            pw.TableHelper.fromTextArray(
              headers: const ['User ID', 'Name', 'Email', 'Role'],
              data: users
                  .map((u) => [
                        u.id,
                        u.username,
                        u.email,
                        u.role.toString(),
                      ])
                  .toList(),
            ),
          ],
        ),
      ),
    );
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/user_balances_${DateTime.now().millisecondsSinceEpoch}.pdf');
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  Future<File> generateTransactionsExcel(List<Map<String, dynamic>> transactions) async {
    final excel = Excel.createExcel();
    final sheet = excel['Transactions'];
    sheet.appendRow([
      TextCellValue('ID'),
      TextCellValue('Amount'),
      TextCellValue('Type'),
      TextCellValue('Date'),
      TextCellValue('Account ID')
    ]);
    for (var tx in transactions) {
      sheet.appendRow([
        TextCellValue(tx['id']?.toString() ?? ''),
        TextCellValue(tx['amount']?.toString() ?? ''),
        TextCellValue(tx['type']?.toString() ?? ''),
        TextCellValue(tx['timestamp']?.toString() ?? ''),
        TextCellValue(tx['accountId']?.toString() ?? ''),
      ]);
    }
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/transactions_${DateTime.now().millisecondsSinceEpoch}.xlsx');
    final bytes = excel.encode();
    if (bytes != null) {
      await file.writeAsBytes(bytes);
    }
    return file;
  }
}
