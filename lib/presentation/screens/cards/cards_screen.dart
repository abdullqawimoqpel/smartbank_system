import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/account_provider.dart';
import '../../providers/card_provider.dart';
import '../../widgets/glass_card.dart';
import '../../../domain/entities/virtual_card.dart';
import 'add_card_screen.dart';

class CardsScreen extends StatefulWidget {
  const CardsScreen({super.key});

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  int _selectedCardIndex = 0;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final accountProvider =
          Provider.of<AccountProvider>(context, listen: false);
      final cardProvider = Provider.of<CardProvider>(context, listen: false);
      if (accountProvider.currentAccount != null) {
        cardProvider.loadCards(accountProvider.currentAccount!.id);
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cardProvider = Provider.of<CardProvider>(context);
    final cards = cardProvider.cards;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Virtual Cards'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const AddCardScreen()))
                  .then((_) => cardProvider.loadCards(
                      Provider.of<AccountProvider>(context, listen: false)
                          .currentAccount!
                          .id));
            },
          ),
        ],
      ),
      body: cards.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.1),
                        shape: BoxShape.circle),
                    child: const Icon(Icons.credit_card,
                        size: 60, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  const Text('No Virtual Cards',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(
                      'Create your first virtual card for secure online payments',
                      style: TextStyle(color: Colors.grey[600])),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const AddCardScreen()));
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Create Card'),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                SizedBox(
                  height: 220,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: cards.length,
                    onPageChanged: (index) =>
                        setState(() => _selectedCardIndex = index),
                    itemBuilder: (context, index) => _buildCard(cards[index]),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    cards.length,
                    (index) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _selectedCardIndex == index
                            ? Theme.of(context).primaryColor
                            : Colors.grey.withOpacity(0.3),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (cards.isNotEmpty)
                  _buildCardDetails(cards[_selectedCardIndex]),
              ],
            ),
    );
  }

  Widget _buildCard(VirtualCard card) {
    final colors = [
      Colors.blue,
      Colors.purple,
      Colors.teal,
      Colors.orange,
      Colors.pink,
      Colors.indigo
    ];
    final primaryColor = colors[card.colorIndex % colors.length];
    final secondaryColor = primaryColor.withOpacity(0.7);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                      child: Text(card.status.toUpperCase(),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(card.cardNumber,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        letterSpacing: 2,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('CARD HOLDER',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 10)),
                          Text(card.cardHolderName,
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
                          Text(card.expiryDate,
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
                          const Text('CVV',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 10)),
                          Text('***',
                              style: const TextStyle(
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

  Widget _buildCardDetails(VirtualCard card) {
    return Expanded(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GlassCard(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: _getStatusColor(card.status).withOpacity(0.1),
                        shape: BoxShape.circle),
                    child: Icon(_getStatusIcon(card.status),
                        color: _getStatusColor(card.status)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Card Status',
                            style: TextStyle(
                                color: Colors.grey[600], fontSize: 12)),
                        Text(card.status.toUpperCase(),
                            style: TextStyle(
                                color: _getStatusColor(card.status),
                                fontWeight: FontWeight.bold,
                                fontSize: 16)),
                      ],
                    ),
                  ),
                  Switch(
                    value: card.status == 'active',
                    onChanged: (value) {
                      // TODO: تغيير حالة البطاقة
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.visibility, color: Colors.blue),
                    title: const Text('Show CVV'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _showCvvDialog(context, card),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.lock, color: Colors.green),
                    title: const Text('Change PIN'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _showChangePinDialog(context, card),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.history, color: Colors.orange),
                    title: const Text('Transaction History'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Security Information',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  _buildSecurityTip(Icons.lock_outline,
                      'Your card details are encrypted and secure'),
                  _buildSecurityTip(
                      Icons.timer_outlined, 'CVV is hidden for your protection'),
                  _buildSecurityTip(Icons.notifications_active_outlined,
                      'You will be notified of all transactions'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () {},
              icon: Icon(
                  card.status == 'active' ? Icons.pause : Icons.play_arrow,
                  color:
                      card.status == 'active' ? Colors.orange : Colors.green),
              label: Text(
                  card.status == 'active' ? 'Freeze Card' : 'Activate Card',
                  style: TextStyle(
                      color: card.status == 'active'
                          ? Colors.orange
                          : Colors.green)),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                    color:
                        card.status == 'active' ? Colors.orange : Colors.green),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecurityTip(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(
              child: Text(text, style: TextStyle(color: Colors.grey[600]))),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'frozen':
        return Colors.orange;
      case 'expired':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'active':
        return Icons.check_circle;
      case 'frozen':
        return Icons.pause_circle;
      case 'expired':
        return Icons.error;
      default:
        return Icons.help;
    }
  }

  void _showCvvDialog(BuildContext context, VirtualCard card) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Security Code'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('For security reasons, please verify your identity',
                style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            TextField(
                obscureText: true,
                decoration: const InputDecoration(
                    labelText: 'Enter PIN', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('CVV Code',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(card.cvv,
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showChangePinDialog(BuildContext context, VirtualCard card) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change PIN'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                obscureText: true,
                maxLength: 4,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Current PIN')),
            TextField(
                obscureText: true,
                maxLength: 4,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'New PIN')),
            TextField(
                obscureText: true,
                maxLength: 4,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'Confirm New PIN')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(onPressed: () {}, child: const Text('Change PIN')),
        ],
      ),
    );
  }
}
