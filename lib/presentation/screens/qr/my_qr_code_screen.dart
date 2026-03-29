import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../providers/account_provider.dart';
import '../../widgets/glass_card.dart';
import '../../../services/qr_service.dart';

class MyQRCodeScreen extends StatelessWidget {
  const MyQRCodeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accountProvider = Provider.of<AccountProvider>(context);
    final account = accountProvider.currentAccount;
    if (account == null) {
      return Scaffold(
          appBar: AppBar(title: const Text('My QR Code')),
          body: const Center(child: Text('No account selected')));
    }
    final qrData = QRService.generateTransferQR(
      accountId: account.id,
      accountName: account.ownerName,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('My QR Code')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GlassCard(
                child: Column(
                  children: [
                    const Text('Scan to pay me',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16)),
                      child: QrImageView(
                          data: qrData,
                          version: QrVersions.auto,
                          size: 200,
                          backgroundColor: Colors.white),
                    ),
                    const SizedBox(height: 20),
                    Text(account.ownerName,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    Text('${account.balance} ${account.currency.symbol}',
                        style:
                            const TextStyle(fontSize: 16, color: Colors.green)),
                    const SizedBox(height: 20),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.info, color: Colors.blue),
                      title: const Text('How it works'),
                      subtitle: const Text(
                          'Others can scan this QR code to send you money directly'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.share),
                label: const Text('Share QR Code'),
                style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
