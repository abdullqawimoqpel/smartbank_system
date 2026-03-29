// TODO Implement this library.
import 'package:flutter/material.dart';
import '../../../domain/entities/digital_product.dart';
import 'product_details_screen.dart';
import 'purchase_history_screen.dart';

class DigitalStoreScreen extends StatefulWidget {
  const DigitalStoreScreen({super.key});

  @override
  State<DigitalStoreScreen> createState() => _DigitalStoreScreenState();
}

class _DigitalStoreScreenState extends State<DigitalStoreScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<DigitalProduct> _products = [
    DigitalProduct(
        id: '1',
        name: 'PUBG UC 1000',
        description: '1000 UC for PUBG Mobile',
        price: 15.0,
        currency: 'USD',
        category: ProductCategory.games,
        imageUrl: 'assets/images/pubg.jpg',
        provider: 'PUBG Mobile'),
    DigitalProduct(
        id: '2',
        name: 'Netflix (1 Month)',
        description: 'Netflix Basic Plan - 1 Month',
        price: 12.0,
        currency: 'USD',
        category: ProductCategory.subscriptions,
        imageUrl: 'assets/images/netflix.jpg',
        provider: 'Netflix'),
    DigitalProduct(
        id: '3',
        name: 'Shahid VIP',
        description: 'Shahid VIP - 1 Month',
        price: 10.0,
        currency: 'USD',
        category: ProductCategory.subscriptions,
        imageUrl: 'assets/images/shahid.jpg',
        provider: 'Shahid'),
    DigitalProduct(
        id: '4',
        name: 'Google Play Gift Card',
        description: 'Google Play Gift Card - \$20',
        price: 18.0,
        currency: 'USD',
        category: ProductCategory.giftCards,
        imageUrl: 'assets/images/google_play.jpg',
        provider: 'Google'),
  ];

  @override
  void initState() {
    super.initState();
    _tabController =
        TabController(length: ProductCategory.values.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Digital Store'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: ProductCategory.values
              .map((c) => Tab(text: c.displayName))
              .toList(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const PurchaseHistoryScreen()));
            },
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: ProductCategory.values.map((category) {
          final categoryProducts =
              _products.where((p) => p.category == category).toList();
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: categoryProducts.length,
            itemBuilder: (context, index) =>
                _buildProductCard(categoryProducts[index]),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildProductCard(DigitalProduct product) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => ProductDetailsScreen(product: product)));
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 120,
              color: Colors.grey[300],
              child: Center(
                child: Icon(
                  product.category == ProductCategory.games
                      ? Icons.games
                      : product.category == ProductCategory.subscriptions
                          ? Icons.tv
                          : Icons.card_giftcard,
                  size: 40,
                  color: Colors.grey[600],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(product.description,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                      maxLines: 2),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${product.price} ${product.currency}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green)),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      ProductDetailsScreen(product: product)));
                        },
                        style: ElevatedButton.styleFrom(
                            minimumSize: const Size(60, 30)),
                        child: const Text('Buy'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
