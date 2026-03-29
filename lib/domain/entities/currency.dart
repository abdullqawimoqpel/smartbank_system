enum Currency {
  USD('USD', 'US Dollar', '\$'),
  EUR('EUR', 'Euro', '€'),
  SAR('SAR', 'Saudi Riyal', '﷼'),
  GBP('GBP', 'British Pound', '£'),
  JPY('JPY', 'Japanese Yen', '¥'),
  YR('YR', 'Yemeni Rial', '﷼');

  final String code;
  final String name;
  final String symbol;
  const Currency(this.code, this.name, this.symbol);

  @override
  String toString() => code;
}