import '../domain/entities/currency.dart';

/// خدمة تحويل العملات (أسعار ثابتة، يمكن تحديثها لاحقاً عبر API)
class CurrencyService {
  static const Map<Currency, double> _baseRates = {
    Currency.USD: 1.0,
    Currency.EUR: 0.92,
    Currency.SAR: 3.75,
    Currency.GBP: 0.79,
    Currency.JPY: 150.5,
    Currency.YR: 250.0,
  };

  /// الحصول على سعر الصرف بين عملتين
  double getRate(Currency from, Currency to) {
    if (from == to) return 1.0;
    final inUSD = 1.0 / _baseRates[from]!;
    return inUSD * _baseRates[to]!;
  }

  /// تحويل مبلغ
  double convert(double amount, Currency from, Currency to) {
    if (from == to) return amount;
    return amount * getRate(from, to);
  }

  /// تحويل مبلغ صحيح (مع التقريب)
  int convertInt(int amount, Currency from, Currency to) {
    return convert(amount.toDouble(), from, to).round();
  }

  /// تنسيق المبلغ مع رمز العملة
  String formatAmount(int amount, Currency currency) {
    return '$amount ${currency.symbol}';
  }
}