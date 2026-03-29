import 'package:flutter/material.dart';
import '../../widgets/glass_card.dart';

class BillPaymentScreen extends StatefulWidget {
  const BillPaymentScreen({super.key});

  @override
  State<BillPaymentScreen> createState() => _BillPaymentScreenState();
}

class _BillPaymentScreenState extends State<BillPaymentScreen> {
  String _selectedBillType = 'electricity';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bill Payment')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GlassCard(
              child: Column(
                children: [
                  const Text('Select Bill Type',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildBillTypeIcon(
                          Icons.lightbulb, 'Electricity', 'electricity'),
                      _buildBillTypeIcon(Icons.water_drop, 'Water', 'water'),
                      _buildBillTypeIcon(Icons.phone, 'Mobile', 'mobile'),
                      _buildBillTypeIcon(Icons.wifi, 'Internet', 'internet'),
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
                    decoration: const InputDecoration(
                        labelText: 'Account/Bill Number',
                        prefixIcon: Icon(Icons.receipt),
                        border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Amount',
                        prefixIcon: Icon(Icons.attach_money),
                        border: OutlineInputBorder()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50)),
              child: const Text('Pay Bill'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBillTypeIcon(IconData icon, String label, String type) {
    final isSelected = _selectedBillType == type;
    return GestureDetector(
      onTap: () => setState(() => _selectedBillType = type),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: isSelected ? Colors.blue : Colors.grey[200],
                shape: BoxShape.circle),
            child:
                Icon(icon, color: isSelected ? Colors.white : Colors.black54),
          ),
          const SizedBox(height: 4),
          Text(label,
              style: TextStyle(
                  color: isSelected ? Colors.blue : Colors.black54,
                  fontWeight: isSelected ? FontWeight.bold : null)),
        ],
      ),
    );
  }
}
