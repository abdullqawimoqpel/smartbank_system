class CurrencyMismatchException implements Exception {
  final int originalAmount;
  final String originalCurrency;
  final int convertedAmount;
  final String convertedCurrency;

  CurrencyMismatchException({
    required this.originalAmount,
    required this.originalCurrency,
    required this.convertedAmount,
    required this.convertedCurrency,
  });

  @override
  String toString() {
    return 'CurrencyMismatchException: Please confirm conversion from $originalAmount $originalCurrency to $convertedAmount $convertedCurrency';
  }
}
