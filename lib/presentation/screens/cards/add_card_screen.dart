import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../providers/account_provider.dart';
import '../../providers/card_provider.dart';
import '../../../domain/entities/virtual_card.dart';
import '../../widgets/glass_card.dart';

class AddCardScreen extends StatefulWidget {
  const AddCardScreen({super.key});

  @override
  State<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cardHolderController = TextEditingController();
  int _selectedColorIndex = 0;
  bool _isLoading = false;

  final List<Color> _colorOptions = [
    Colors.blue,
    Colors.purple,
    Colors.teal,
    Colors.orange,
    Colors.pink,
    Colors.indigo,
    Colors.green,
    Colors.red
  ];

  @override
  void initState() {
    super.initState();
    final accountProvider =
        Provider.of<AccountProvider>(context, listen: false);
    _cardHolderController.text =
        accountProvider.currentAccount?.ownerName ?? '';
  }

  @override
  void dispose() {
    _cardHolderController.dispose();
    super.dispose();
  }

  Future<void> _createCard() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final accountProvider =
        Provider.of<AccountProvider>(context, listen: false);
    final cardProvider = Provider.of<CardProvider>(context, listen: false);
    final cardNumber = _generateCardNumber();
    final cvv = _generateCVV();
    final expiryDate = _generateExpiryDate();
    final card = VirtualCard(
      id: const Uuid().v4(),
      accountId: accountProvider.currentAccount!.id,
      cardNumber: cardNumber,
      cvv: cvv,
      expiryDate: expiryDate,
      cardHolderName: _cardHolderController.text,
      status: 'active',
      colorIndex: _selectedColorIndex,
      pin: '0000',
      createdAt: DateTime.now(),
    );
    final success = await cardProvider.createCard(card);
    setState(() => _isLoading = false);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Card created successfully'),
          backgroundColor: Colors.green));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(cardProvider.error ?? 'Failed to create card'),
          backgroundColor: Colors.red));
    }
  }

  String _generateCardNumber() {
    final numbers = List.generate(
        16, (_) => (DateTime.now().microsecondsSinceEpoch % 10).abs());
    return numbers.join();
  }

  String _generateCVV() =>
      (DateTime.now().microsecondsSinceEpoch % 900 + 100).toInt().toString();
  String _generateExpiryDate() {
    final expiry = DateTime(DateTime.now().year + 3, DateTime.now().month, 1);
    return '${expiry.month.toString().padLeft(2, '0')}/${expiry.year.toString().substring(2)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Virtual Card')),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildCardPreview(),
                  const SizedBox(height: 24),
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Card Details',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _cardHolderController,
                          decoration: const InputDecoration(
                              labelText: 'Cardholder Name',
                              prefixIcon: Icon(Icons.person),
                              border: OutlineInputBorder()),
                          validator: (v) =>
                              v == null || v.isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),
                        const Text('Card Color',
                            style: TextStyle(fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 50,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _colorOptions.length,
                            itemBuilder: (context, index) {
                              final color = _colorOptions[index];
                              return GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedColorIndex = index),
                                child: Container(
                                  width: 50,
                                  height: 50,
                                  margin: const EdgeInsets.only(right: 8),
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                    border: _selectedColorIndex == index
                                        ? Border.all(
                                            color: Colors.white, width: 3)
                                        : null,
                                    boxShadow: [
                                      BoxShadow(
                                          color: color.withOpacity(0.3),
                                          blurRadius: 8,
                                          spreadRadius: 2)
                                    ],
                                  ),
                                  child: _selectedColorIndex == index
                                      ? const Icon(Icons.check,
                                          color: Colors.white)
                                      : null,
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8)),
                          child: const Row(
                            children: [
                              Icon(Icons.info, color: Colors.blue),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                    'Your virtual card will be created with a random number, CVV, and expiry date. You can change the PIN after creation.',
                                    style: TextStyle(fontSize: 12)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _createCard,
                    style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50)),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Create Card'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardPreview() {
    final primaryColor = _colorOptions[_selectedColorIndex];
    final secondaryColor = primaryColor.withOpacity(0.7);
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [secondaryColor, primaryColor]),
        boxShadow: [
          BoxShadow(
              color: primaryColor.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10))
        ],
      ),
      child: Stack(
        children: [
          Positioned(
              top: -20,
              right: -20,
              child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.1)))),
          Positioned(
              bottom: -30,
              left: -30,
              child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.1)))),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Icon(Icons.credit_card,
                        color: Colors.white, size: 30),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12)),
                      child: const Text('VIRTUAL',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                const Text('•••• •••• •••• ••••',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        letterSpacing: 2,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 30),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('CARD HOLDER',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 10)),
                          Text(
                              _cardHolderController.text.isEmpty
                                  ? 'YOUR NAME'
                                  : _cardHolderController.text.toUpperCase(),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('EXPIRES',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 10)),
                          const Text('MM/YY',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
