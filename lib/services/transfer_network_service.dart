import 'dart:convert';
import 'package:http/http.dart' as http;
import '../domain/entities/money_transfer_network.dart';

/// خدمة التكامل مع شبكات الصرافة المحلية
class TransferNetworkService {
  static const Map<TransferNetwork, String> _apiEndpoints = {
    TransferNetwork.hpFast: 'https://api.hpfast.com/v1/transfer',
    TransferNetwork.almumayaz: 'https://api.almumayaz.com/v1/transfer',
    TransferNetwork.alakwaa: 'https://api.alakwaa.com/v1/transfer',
    TransferNetwork.barq: 'https://api.barqexpress.com/v1/transfer',
    TransferNetwork.alnajm: 'https://api.alnajm.com/v1/transfer',
    TransferNetwork.yemenExpress: 'https://api.yemenexpress.com/v1/transfer',
    TransferNetwork.dadiah: 'https://api.dadiah.com/v1/transfer',
    TransferNetwork.alhattar: 'https://api.alhattar.com/v1/transfer',
  };

  /// تنفيذ تحويل عبر شبكة محددة
  Future<Map<String, dynamic>> transferViaNetwork({
    required TransferNetwork network,
    required String senderName,
    required String senderPhone,
    required String receiverName,
    required String receiverPhone,
    required double amount,
    required String currency,
    String? note,
  }) async {
    try {
      final url = Uri.parse(_apiEndpoints[network]!);
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'sender_name': senderName,
          'sender_phone': senderPhone,
          'receiver_name': receiverName,
          'receiver_phone': receiverPhone,
          'amount': amount,
          'currency': currency,
          'note': note,
        }),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Transfer failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  /// الحصول على قائمة الشبكات المتاحة (يمكن الاتصال بـ API لمعرفة المتاحة)
  Future<List<TransferNetwork>> getAvailableNetworks() async {
    return TransferNetwork.values;
  }

  /// حساب رسوم التحويل حسب الشبكة
  Future<double> getNetworkFee(TransferNetwork network, double amount) async {
    switch (network) {
      case TransferNetwork.hpFast:
        return amount * 0.01; // 1%
      case TransferNetwork.almumayaz:
        return amount * 0.015;
      case TransferNetwork.alakwaa:
        return amount * 0.012;
      default:
        return amount * 0.02;
    }
  }
}
