import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/account_provider.dart';
import '../../widgets/glass_card.dart';

class PaymentConfirmationScreen extends StatefulWidget {
  final String accountId;
  final String accountName;
  final String? presetAmount;
  final String? presetCurrency;

  const PaymentConfirmationScreen({
    super.key,
    required this.accountId,
    required this.accountName,
    this.presetAmount,
    this.presetCurrency,
  });

  @override
  State<PaymentConfirmationScreen> createState() =>
      _PaymentConfirmationScreenState();
}

class _PaymentConfirmationScreenState extends State<PaymentConfirmationScreen> {
  final _amountController = TextEditingController();
  String _selectedCurrency = 'YER';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.presetAmount != null)
      _amountController.text = widget.presetAmount!;
    if (widget.presetCurrency != null)
      _selectedCurrency = widget.presetCurrency!;
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _processPayment() async {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please enter valid amount'),
          backgroundColor: Colors.red));
      return;
    }
    setState(() => _isLoading = true);
    // محاكاة معالجة الدفع
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _isLoading = false);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Payment Successful'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 60),
            const SizedBox(height: 16),
            Text('You have sent $amount $_selectedCurrency to'),
            const SizedBox(height: 4),
            Text(widget.accountName,
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accountProvider = Provider.of<AccountProvider>(context);
    final myAccount = accountProvider.currentAccount;
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Payment')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  GlassCard(
                    child: Column(
                      children: [
                        const Text('Payment Details',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                              color: Colors.grey.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12)),
                          child: Row(
                            children: [
                              CircleAvatar(
                                  radius: 30,
                                  backgroundColor: Colors.blue.withOpacity(0.1),
                                  child: const Icon(Icons.person,
                                      color: Colors.blue, size: 30)),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Receiving from',
                                        style: TextStyle(
                                            color: Colors.grey, fontSize: 12)),
                                    Text(widget.accountName,
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                              color: Colors.grey.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12)),
                          child: Row(
                            children: [
                              CircleAvatar(
                                  radius: 30,
                                  backgroundColor:
                                      Colors.green.withOpacity(0.1),
                                  child: const Icon(Icons.account_balance,
                                      color: Colors.green, size: 30)),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('From your account',
                                        style: TextStyle(
                                            color: Colors.grey, fontSize: 12)),
                                    Text(myAccount?.ownerName ?? 'My Account',
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold)),
                                    Text(
                                        'Balance: ${myAccount?.balance ?? 0} ${myAccount?.currency.symbol ?? ''}',
                                        style: TextStyle(
                                            color: (myAccount?.balance ?? 0) > 0
                                                ? Colors.green
                                                : Colors.red)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                controller: _amountController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                    labelText: 'Amount',
                                    prefixIcon: Icon(Icons.attach_money)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: _selectedCurrency,
                                decoration: const InputDecoration(
                                    border: OutlineInputBorder()),
                                items: const [
                                  DropdownMenuItem(
                                      value: 'YER', child: Text('YER')),
                                  DropdownMenuItem(
                                      value: 'SAR', child: Text('SAR')),
                                  DropdownMenuItem(
                                      value: 'USD', child: Text('USD')),
                                ],
                                onChanged: (v) =>
                                    setState(() => _selectedCurrency = v!),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _processPayment,
                      child: const Text('Confirm Payment',
                          style: TextStyle(fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
