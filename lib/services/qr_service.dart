import 'dart:convert';

/// خدمة توليد وقراءة QR Code للمدفوعات
class QRService {
  /// توليد QR Code للتحويل (JSON)
  static String generateTransferQR({
    required String accountId,
    required String accountName,
    String? amount,
    String? currency,
  }) {
    final data = {
      'type': 'transfer',
      'accountId': accountId,
      'accountName': accountName,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    return jsonEncode(data);
  }

  /// تحليل QR Code المستلم
  static Map<String, dynamic>? parseQR(String qrData) {
    try {
      final data = jsonDecode(qrData);
      if (data['type'] == 'transfer') {
        return data;
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
