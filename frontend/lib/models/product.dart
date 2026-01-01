class Product {
  final int? id;
  final String name;
  final String description;
  final double price;
  final String? imageUrl;
  final int stock;
  final String category;
  final double deliveryCharge;
  final int merchantId;

  Product({
    this.id,
    required this.name,
    required this.description,
    required this.price,
    this.imageUrl,
    required this.stock,
    required this.category,
    this.deliveryCharge = 0.0,
    required this.merchantId,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      price: (json['price'] as num).toDouble(),
      imageUrl: json['image_url'],
      stock: json['stock'] ?? 0,
      category: json['category'],
      deliveryCharge: (json['delivery_charge'] as num?)?.toDouble() ?? 0.0,
      merchantId: json['merchant_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'image_url': imageUrl,
      'stock': stock,
      'category': category,
      'delivery_charge': deliveryCharge,
      'merchant_id': merchantId,
    };
  }
}
