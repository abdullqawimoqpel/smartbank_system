import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/account_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/service_card.dart';
import '../transfer/network_transfer_screen.dart';
import '../qr/my_qr_code_screen.dart';
import '../qr/scan_qr_screen.dart';
import '../store/digital_store_screen.dart';
import '../agents/agents_map_screen.dart';

/// شاشة الخدمات المتكاملة (مركز الخدمات)
class NewServicesScreen extends StatelessWidget {
  const NewServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accountProvider = Provider.of<AccountProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Services'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // بطاقة الرصيد السريع
            GlassCard(
              
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.account_balance_wallet,
                        color: Colors.blue),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Your Balance',
                          style: TextStyle(color: Colors.grey),
                        ),
                        Text(
                          '${accountProvider.balance} ${accountProvider.currency.symbol}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // قسم التحويلات المالية
            const Text(
              'Money Transfers',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.9,
              children: [
                ServiceCard(
                  icon: Icons.swap_horiz,
                  label: 'Between\nAccounts',
                  color: Colors.blue,
                  onTap: () {
                    Navigator.pushNamed(context, '/transfer');
                  },
                ),
                ServiceCard(
                  icon: Icons.account_balance,
                  label: 'Local\nNetworks',
                  color: Colors.green,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const NetworkTransferScreen()),
                    );
                  },
                ),
                ServiceCard(
                  icon: Icons.public,
                  label: 'International',
                  color: Colors.purple,
                  onTap: () {
                    // TODO: International transfer screen
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),

            // قسم QR والمدفوعات
            const Text(
              'QR Payments',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.9,
              children: [
                ServiceCard(
                  icon: Icons.qr_code,
                  label: 'My QR\nCode',
                  color: Colors.orange,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MyQRCodeScreen()),
                    );
                  },
                ),
                ServiceCard(
                  icon: Icons.qr_code_scanner,
                  label: 'Scan &\nPay',
                  color: Colors.teal,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ScanQRScreen()),
                    );
                  },
                ),
                ServiceCard(
                  icon: Icons.history,
                  label: 'Payment\nHistory',
                  color: Colors.brown,
                  onTap: () {
                    // TODO: Payment history screen
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),

            // قسم المتجر الرقمي
            const Text(
              'Digital Store',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.9,
              children: [
                ServiceCard(
                  icon: Icons.games,
                  label: 'Games &\nUC',
                  color: Colors.red,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const DigitalStoreScreen()),
                    );
                  },
                ),
                ServiceCard(
                  icon: Icons.tv,
                  label: 'Netflix &\nShahid',
                  color: Colors.deepPurple,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const DigitalStoreScreen()),
                    );
                  },
                ),
                ServiceCard(
                  icon: Icons.card_giftcard,
                  label: 'Gift\nCards',
                  color: Colors.pink,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const DigitalStoreScreen()),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),

            // قسم الوكلاء والخدمات المحلية
            const Text(
              'Local Services',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.9,
              children: [
                ServiceCard(
                  icon: Icons.location_on,
                  label: 'Agent\nLocator',
                  color: Colors.cyan,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AgentsMapScreen()),
                    );
                  },
                ),
                ServiceCard(
                  icon: Icons.phone_in_talk,
                  label: 'Recharge\nBalance',
                  color: Colors.lime,
                  onTap: () {
                    // TODO: Recharge screen
                  },
                ),
                ServiceCard(
                  icon: Icons.receipt,
                  label: 'Bill\nPayment',
                  color: Colors.indigo,
                  onTap: () {
                    // TODO: Bill payment screen
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
