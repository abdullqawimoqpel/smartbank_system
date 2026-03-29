import 'package:flutter/material.dart';
import '../../widgets/glass_card.dart';

class RechargeScreen extends StatefulWidget {
  const RechargeScreen({super.key});

  @override
  State<RechargeScreen> createState() => _RechargeScreenState();
}

class _RechargeScreenState extends State<RechargeScreen> {
  String _selectedNetwork = 'mtn';
  final _phoneController = TextEditingController();
  final _amountController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recharge Balance')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GlassCard(
              child: Column(
                children: [
                  const Text('Select Network',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildNetworkIcon('MTN', 'mtn'),
                      _buildNetworkIcon('Yemen Mobile', 'ym'),
                      _buildNetworkIcon('SabaFon', 'saba'),
                      _buildNetworkIcon('Y Telecom', 'y'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                children: [
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                        labelText: 'Phone Number',
                        prefixIcon: Icon(Icons.phone),
                        border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Amount',
                        prefixIcon: Icon(Icons.attach_money),
                        border: OutlineInputBorder()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                children: [
                  const Row(children: [Text('Suggested Amounts:')]),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [100, 200, 500, 1000, 2000].map((amount) {
                      return ChoiceChip(
                        label: Text('$amount'),
                        selected: false,
                        onSelected: (selected) => setState(
                            () => _amountController.text = amount.toString()),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50)),
              child: const Text('Recharge Now'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNetworkIcon(String name, String network) {
    final isSelected = _selectedNetwork == network;
    return GestureDetector(
      onTap: () => setState(() => _selectedNetwork = network),
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
                color: isSelected ? Colors.blue : Colors.grey[200],
                shape: BoxShape.circle),
            child: Center(
                child: Text(name[0],
                    style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black54,
                        fontWeight: FontWeight.bold))),
          ),
          const SizedBox(height: 4),
          Text(name,
              style: TextStyle(
                  fontSize: 10,
                  color: isSelected ? Colors.blue : Colors.black54)),
        ],
      ),
    );
  }
}
