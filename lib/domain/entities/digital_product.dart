enum ProductCategory {
  games('🎮 Games'),
  subscriptions('📺 Subscriptions'),
  recharge('📱 Recharge'),
  giftCards('🎁 Gift Cards');

  final String displayName;
  const ProductCategory(this.displayName);
}

class DigitalProduct {
  final String id;
  final String name;
  final String description;
  final double price;
  final String currency;
  final ProductCategory category;
  final String imageUrl;
  final String? provider;
  final bool isAvailable;

  DigitalProduct({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.currency,
    required this.category,
    required this.imageUrl,
    this.provider,
    this.isAvailable = true,
  });

  factory DigitalProduct.fromJson(Map<String, dynamic> json) {
    return DigitalProduct(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      price: json['price'],
      currency: json['currency'],
      category: ProductCategory.values[json['category']],
      imageUrl: json['imageUrl'],
      provider: json['provider'],
      isAvailable: json['isAvailable'] ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'price': price,
    'currency': currency,
    'category': category.index,
    'imageUrl': imageUrl,
    'provider': provider,
    'isAvailable': isAvailable,
  };
}
