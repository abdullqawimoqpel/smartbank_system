import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/account_provider.dart';
import '../../widgets/glass_card.dart';
import '../../../domain/entities/money_transfer_network.dart';
import '../../../services/transfer_network_service.dart';

class NetworkTransferScreen extends StatefulWidget {
  const NetworkTransferScreen({super.key});

  @override
  State<NetworkTransferScreen> createState() => _NetworkTransferScreenState();
}

class _NetworkTransferScreenState extends State<NetworkTransferScreen> {
  final _formKey = GlobalKey<FormState>();
  final _senderNameController = TextEditingController();
  final _senderPhoneController = TextEditingController();
  final _receiverNameController = TextEditingController();
  final _receiverPhoneController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  TransferNetwork? _selectedNetwork;
  String _selectedCurrency = 'YER';
  bool _isLoading = false;
  double _estimatedFee = 0;
  double _totalAmount = 0;
  List<TransferNetwork> _availableNetworks = [];

  @override
  void initState() {
    super.initState();
    _loadNetworks();
    _amountController.addListener(_calculateFee);
  }

  Future<void> _loadNetworks() async {
    setState(() => _isLoading = true);
    final service = TransferNetworkService();
    final networks = await service.getAvailableNetworks();
    setState(() {
      _availableNetworks = networks;
      _isLoading = false;
    });
  }

  void _calculateFee() {
    if (_selectedNetwork == null) return;
    final amount = double.tryParse(_amountController.text) ?? 0;
    if (amount <= 0) return;
    final service = TransferNetworkService();
    service.getNetworkFee(_selectedNetwork!, amount).then((fee) {
      setState(() {
        _estimatedFee = fee;
        _totalAmount = amount + fee;
      });
    });
  }

  Future<void> _submitTransfer() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedNetwork == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a network')));
      return;
    }
    setState(() => _isLoading = true);
    try {
      final service = TransferNetworkService();
      final result = await service.transferViaNetwork(
        network: _selectedNetwork!,
        senderName: _senderNameController.text,
        senderPhone: _senderPhoneController.text,
        receiverName: _receiverNameController.text,
        receiverPhone: _receiverPhoneController.text,
        amount: double.parse(_amountController.text),
        currency: _selectedCurrency,
        note: _noteController.text.isNotEmpty ? _noteController.text : null,
      );
      if (!mounted) return;
      _showSuccessDialog(result['reference_number'] ?? 'N/A');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Transfer failed: $e'), backgroundColor: Colors.red));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSuccessDialog(String reference) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Transfer Initiated'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 60),
            const SizedBox(height: 16),
            const Text('Your transfer has been initiated successfully'),
            Text('Reference: $reference',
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
    return Scaffold(
      appBar: AppBar(title: const Text('Transfer via Networks')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GlassCard(
                child: Column(
                  children: [
                    const Text('Select Network',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 1.2,
                      ),
                      itemCount: _availableNetworks.length,
                      itemBuilder: (context, index) {
                        final net = _availableNetworks[index];
                        final isSelected = _selectedNetwork == net;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedNetwork = net;
                              _calculateFee();
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.blue.withOpacity(0.1)
                                  : Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                              border: isSelected
                                  ? Border.all(color: Colors.blue, width: 2)
                                  : null,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                      color: Colors.blue.withOpacity(0.1),
                                      shape: BoxShape.circle),
                                  child: const Icon(Icons.account_balance,
                                      size: 20),
                                ),
                                const SizedBox(height: 4),
                                Text(net.arabicName,
                                    style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : null)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GlassCard(
                child: Column(
                  children: [
                    const Text('Sender Information',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _senderNameController,
                      decoration: const InputDecoration(
                          labelText: 'Sender Name',
                          prefixIcon: Icon(Icons.person)),
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _senderPhoneController,
                      decoration: const InputDecoration(
                          labelText: 'Sender Phone',
                          prefixIcon: Icon(Icons.phone)),
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Required' : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GlassCard(
                child: Column(
                  children: [
                    const Text('Receiver Information',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _receiverNameController,
                      decoration: const InputDecoration(
                          labelText: 'Receiver Name',
                          prefixIcon: Icon(Icons.person_outline)),
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _receiverPhoneController,
                      decoration: const InputDecoration(
                          labelText: 'Receiver Phone',
                          prefixIcon: Icon(Icons.phone_outlined)),
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Required' : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GlassCard(
                child: Column(
                  children: [
                    const Text('Transfer Details',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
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
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Required';
                              final amt = double.tryParse(v);
                              if (amt == null || amt <= 0)
                                return 'Invalid amount';
                              return null;
                            },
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
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _noteController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                          labelText: 'Note (Optional)',
                          prefixIcon: Icon(Icons.note)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (_selectedNetwork != null &&
                  _amountController.text.isNotEmpty) ...[
                GlassCard(
                  color: Colors.blue.withOpacity(0.1),
                  child: Column(
                    children: [
                      const Text('Transfer Summary',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      _buildSummaryRow('Network Fee',
                          '${_estimatedFee.toStringAsFixed(2)} $_selectedCurrency'),
                      _buildSummaryRow('Total Amount',
                          '${_totalAmount.toStringAsFixed(2)} $_selectedCurrency',
                          isTotal: true),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _submitTransfer,
                  child: const Text('Initiate Transfer',
                      style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(value,
              style: TextStyle(
                  fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
                  fontSize: isTotal ? 16 : 14,
                  color: isTotal ? Colors.green : null)),
        ],
      ),
    );
  }
}
