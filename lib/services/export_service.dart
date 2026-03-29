//import 'dart:io';
//import 'package:pdf/pdf.dart';
//import 'package:pdf/widgets.dart' as pw;
//import 'package:excel/excel.dart';
//import 'package:share_plus/share_plus.dart';
//import 'package:path_provider/path_provider.dart';
//import 'package:intl/intl.dart';
//import '../domain/entities/transaction.dart';
//import '../domain/entities/account_entity.dart';
//import '../domain/entities/currency.dart';
//import '../core/utils/logger.dart';
//
///// خدمة تصدير كشوفات الحساب إلى PDF و Excel
//class ExportService {
//  static final DateFormat _dateFormat = DateFormat('yyyy-MM-dd HH:mm');
//  static final NumberFormat _numberFormat = NumberFormat('#,##0.00');
//
//  /// تصدير المعاملات إلى ملف PDF
//  static Future<String?> exportToPdf({
//    required List<Transaction> transactions,
//    required AccountEntity account,
//    DateTime? startDate,
//    DateTime? endDate,
//  }) async {
//    try {
//      final pdf = pw.Document();
//      pdf.addPage(
//        pw.Page(
//          pageFormat: PdfPageFormat.a4,
//          build: (context) => pw.Column(
//            crossAxisAlignment: pw.CrossAxisAlignment.start,
//            children: [
//              pw.Header(
//                level: 0,
//                child: pw.Text(
//                  'Account Statement',
//                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
//                ),
//              ),
//              pw.SizedBox(height: 20),
//              pw.Text('Account Holder: ${account.ownerName}'),
//              pw.Text('Account Number: ${account.id}'),
//              pw.Text('Currency: ${account.currency.symbol}'),
//              pw.Text('Current Balance: ${_formatAmount(account.balance, account.currency)}'),
//              if (startDate != null || endDate != null) ...[
//                pw.SizedBox(height: 10),
//                pw.Text(
//                  'Period: ${startDate != null ? _dateFormat.format(startDate) : 'Start'} - '
//                  '${endDate != null ? _dateFormat.format(endDate) : 'End'}',
//                ),
//              ],
//              pw.SizedBox(height: 20),
//              pw.Text(
//                'Transactions',
//                style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
//              ),
//              pw.SizedBox(height: 10),
//              pw.TableHelper.fromTextArray(
//                headers: const ['Date', 'Type', 'Amount', 'Description'],
//                data: transactions.map((t) {
//                  return [
//                    _dateFormat.format(t.timestamp),
//                    _capitalize(t.type),
//                    '${t.amount > 0 ? '+' : '-'} ${_numberFormat.format(t.amount.abs())} ${account.currency.symbol}',
//                    t.description ?? '-',
//                  ];
//                }).toList(),
//                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
//                headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
//              ),
//            ],
//          ),
//        ),
//      );
//
//      final output = await getTemporaryDirectory();
//      final fileName = 'statement_${DateTime.now().millisecondsSinceEpoch}.pdf';
//      final file = File('${output.path}/$fileName');
//      await file.writeAsBytes(await pdf.save());
//      return file.path;
//    } catch (e, s) {
//      AppLogger.e('Error exporting to PDF', error: e, stackTrace: s);
//      return null;
//    }
//  }
//
//  /// تصدير المعاملات إلى ملف Excel
//  static Future<String?> exportToExcel({
//    required List<Transaction> transactions,
//    required AccountEntity account,
//  }) async {
//    try {
//      final excel = Excel.createExcel();
//      final sheet = excel['Statement'];
//
//      sheet.appendRow(['Account Statement']);
//      sheet.appendRow(['Generated:', _dateFormat.format(DateTime.now())]);
//      sheet.appendRow(['Account Holder:', account.ownerName]);
//      sheet.appendRow(['Account Number:', account.id]);
//      sheet.appendRow(['Currency:', account.currency.symbol]);
//      sheet.appendRow(['Current Balance:', _formatAmount(account.balance, account.currency)]);
//      sheet.appendRow([]);
//      sheet.appendRow(['Date', 'Type', 'Amount', 'Description', 'Location']);
//
//      for (var t in transactions) {
//        sheet.appendRow([
//          _dateFormat.format(t.timestamp),
//          _capitalize(t.type),
//          '${t.amount > 0 ? '+' : '-'} ${_numberFormat.format(t.amount.abs())}',
//          t.description ?? '',
//          t.locationAddress ?? '',
//        ]);
//      }
//
//      final output = await getTemporaryDirectory();
//      final fileName = 'statement_${DateTime.now().millisecondsSinceEpoch}.xlsx';
//      final file = File('${output.path}/$fileName');
//      final fileBytes = excel.encode();
//      if (fileBytes != null) {
//        await file.writeAsBytes(fileBytes);
//        return file.path;
//      }
//      return null;
//    } catch (e, s) {
//      AppLogger.e('Error exporting to Excel', error: e, stackTrace: s);
//      return null;
//    }
//  }
//
//  /// مشاركة الملف عبر التطبيقات
//  static Future<bool> shareFile(String filePath) async {
//    try {
//      final file = File(filePath);
//      if (!await file.exists()) return false;
//      await Share.shareXFiles([XFile(filePath)], text: 'Account Statement');
//      return true;
//    } catch (e, s) {
//      AppLogger.e('Error sharing file', error: e, stackTrace: s);
//      return false;
//    }
//  }
//
//  static String _formatAmount(int amount, Currency currency) {
//    return '${_numberFormat.format(amount)} ${currency.symbol}';
//  }
//
//  static String _capitalize(String s) {
//    if (s.isEmpty) return s;
//    return s[0].toUpperCase() + s.substring(1);
//  }
//}

import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:excel/excel.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../domain/entities/transaction.dart';
import '../domain/entities/account_entity.dart';
import '../core/utils/logger.dart';
import '../domain/entities/currency.dart';
/// خدمة تصدير كشوفات الحساب إلى PDF و Excel
class ExportService {
  static final DateFormat _dateFormat = DateFormat('yyyy-MM-dd HH:mm');
  static final NumberFormat _numberFormat = NumberFormat('#,##0.00');

  /// تصدير المعاملات إلى ملف PDF
  static Future<String?> exportToPdf({
    required List<Transaction> transactions,
    required AccountEntity account,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final pdf = pw.Document();
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (context) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text(
                  'Account Statement',
                  style: pw.TextStyle(
                      fontSize: 24, fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Text('Account Holder: ${account.ownerName}'),
              pw.Text('Account Number: ${account.id}'),
              pw.Text('Currency: ${account.currency.symbol}'),
              pw.Text(
                  'Current Balance: ${_formatAmount(account.balance, account.currency)}'),
              if (startDate != null || endDate != null) ...[
                pw.SizedBox(height: 10),
                pw.Text(
                  'Period: ${startDate != null ? _dateFormat.format(startDate) : 'Start'} - '
                  '${endDate != null ? _dateFormat.format(endDate) : 'End'}',
                ),
              ],
              pw.SizedBox(height: 20),
              pw.Text(
                'Transactions',
                style:
                    pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 10),
              pw.TableHelper.fromTextArray(
                headers: const ['Date', 'Type', 'Amount', 'Description'],
                data: transactions.map((t) {
                  return [
                    _dateFormat.format(t.timestamp),
                    _capitalize(t.type),
                    '${t.amount > 0 ? '+' : '-'} ${_numberFormat.format(t.amount.abs())} ${account.currency.symbol}',
                    t.description ?? '-',
                  ];
                }).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                headerDecoration:
                    const pw.BoxDecoration(color: PdfColors.grey300),
              ),
            ],
          ),
        ),
      );

      final output = await getTemporaryDirectory();
      final fileName = 'statement_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File('${output.path}/$fileName');
      await file.writeAsBytes(await pdf.save());
      return file.path;
    } catch (e, s) {
      AppLogger.e('Error exporting to PDF', error: e, stackTrace: s);
      return null;
    }
  }

  /// تصدير المعاملات إلى ملف Excel
  static Future<String?> exportToExcel({
    required List<Transaction> transactions,
    required AccountEntity account,
  }) async {
    try {
      final excel = Excel.createExcel();
      final sheet = excel['Statement'];

      sheet.appendRow([TextCellValue('Account Statement')]);
      sheet.appendRow([TextCellValue('Generated:'), TextCellValue(_dateFormat.format(DateTime.now()))]);
      sheet.appendRow([TextCellValue('Account Holder:'), TextCellValue(account.ownerName)]);
      sheet.appendRow([TextCellValue('Account Number:'), TextCellValue(account.id)]);
      sheet.appendRow([TextCellValue('Currency:'), TextCellValue(account.currency.symbol)]);
      sheet.appendRow([
        TextCellValue('Current Balance:'),
        TextCellValue(_formatAmount(account.balance, account.currency))
      ]);
      sheet.appendRow([]);
      sheet.appendRow([TextCellValue('Date'), TextCellValue('Type'), TextCellValue('Amount'), TextCellValue('Description'), TextCellValue('Location')]);

      for (var t in transactions) {
        sheet.appendRow([
          TextCellValue(_dateFormat.format(t.timestamp)),
          TextCellValue(_capitalize(t.type)),
          TextCellValue('${t.amount > 0 ? '+' : '-'} ${_numberFormat.format(t.amount.abs())}'),
          TextCellValue(t.description ?? ''),
          TextCellValue(t.locationAddress ?? ''),
        ]);
      }

      final output = await getTemporaryDirectory();
      final fileName =
          'statement_${DateTime.now().millisecondsSinceEpoch}.xlsx';
      final file = File('${output.path}/$fileName');
      final fileBytes = excel.encode();
      if (fileBytes != null) {
        await file.writeAsBytes(fileBytes);
        return file.path;
      }
      return null;
    } catch (e, s) {
      AppLogger.e('Error exporting to Excel', error: e, stackTrace: s);
      return null;
    }
  }

  /// مشاركة الملف عبر التطبيقات
  static Future<bool> shareFile(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return false;
      await Share.shareXFiles([XFile(filePath)], text: 'Account Statement');
      return true;
    } catch (e, s) {
      AppLogger.e('Error sharing file', error: e, stackTrace: s);
      return false;
    }
  }

  static String _formatAmount(int amount, Currency currency) {
    return '${_numberFormat.format(amount)} ${currency.symbol}';
  }

  static String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }
}
