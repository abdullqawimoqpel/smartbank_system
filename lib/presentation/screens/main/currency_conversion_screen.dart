import 'package:flutter/material.dart';
import '../../../domain/entities/currency.dart';
import '../../../services/currency_service.dart';
import '../../../core/localization/app_localizations.dart';
import '../../theme/responsive.dart';

class CurrencyConversionScreen extends StatefulWidget {
  const CurrencyConversionScreen({super.key});

  @override
  State<CurrencyConversionScreen> createState() => _CurrencyConversionScreenState();
}

class _CurrencyConversionScreenState extends State<CurrencyConversionScreen> {
  final TextEditingController _amountController = TextEditingController();
  Currency _fromCurrency = Currency.USD;
  Currency _toCurrency = Currency.EUR;
  double _result = 0;
  final CurrencyService _currencyService = CurrencyService();

  void _convert() {
    final amount = double.tryParse(_amountController.text) ?? 0;
    if (amount <= 0) return;
    final converted = _currencyService.convert(amount, _fromCurrency, _toCurrency);
    setState(() {
      _result = converted;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isCompact = Responsive.isCompact(context);
    final pad = isCompact ? 12.0 : 16.0;
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.translate('currency_converter'))),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(pad),
        child: Column(
          children: [
            // حقل إدخال المبلغ
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.translate('amount'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // اختيار العملة المصدر
            DropdownButtonFormField<Currency>(
              value: _fromCurrency,
              isExpanded: true,
              items: Currency.values.map((c) {
                return DropdownMenuItem(
                  value: c,
                  child: Text(
                    '${c.name} (${c.symbol})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => _fromCurrency = value!);
              },
              decoration: InputDecoration(labelText: AppLocalizations.of(context)!.translate('from_currency'), border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 16),

            // اختيار العملة الهدف
            DropdownButtonFormField<Currency>(
              value: _toCurrency,
              isExpanded: true,
              items: Currency.values.map((c) {
                return DropdownMenuItem(
                  value: c,
                  child: Text(
                    '${c.name} (${c.symbol})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => _toCurrency = value!);
              },
              decoration: InputDecoration(labelText: AppLocalizations.of(context)!.translate('to_currency'), border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 24),

            // زر التحويل
            ElevatedButton(
              onPressed: _convert,
              child: Text(AppLocalizations.of(context)!.translate('convert_btn')),
            ),
            const SizedBox(height: 24),

            // عرض النتيجة
            if (_result > 0)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$_result ${_toCurrency.symbol}',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
