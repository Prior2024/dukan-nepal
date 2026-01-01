import 'package:dukan_nepal/models/product.dart';

class OrderItem {
  final int? id;
  final int productId;
  final String productName;
  final int quantity;
  final double price;

  OrderItem({
    this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'],
      productId: json['product_id'],
      productName: json['product_name'],
      quantity: json['quantity'],
      price: (json['price'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'quantity': quantity,
    };
  }
}

class Order {
  final int? id;
  final int customerId;
  final int merchantId;
  final double total;
  final String status;
  final String deliveryAddress;
  final double? latitude;
  final double? longitude;
  final List<OrderItem> items;
  final String createdAt;

  Order({
    this.id,
    required this.customerId,
    required this.merchantId,
    required this.total,
    required this.status,
    required this.deliveryAddress,
    this.latitude,
    this.longitude,
    required this.items,
    required this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    var itemsList = json['items'] as List;
    List<OrderItem> items = itemsList.map((i) => OrderItem.fromJson(i)).toList();

    return Order(
      id: json['id'],
      customerId: json['customer_id'],
      merchantId: json['merchant_id'],
      total: (json['total'] as num).toDouble(),
      status: json['status'],
      deliveryAddress: json['delivery_address'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      items: items,
      createdAt: json['created_at'],
    );
  }
}
