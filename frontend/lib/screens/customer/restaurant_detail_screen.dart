import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../../services/api_service.dart';
import '../../models/product.dart';
import '../../theme.dart';

class RestaurantDetailScreen extends StatefulWidget {
  final int merchantId;
  final String merchantName;
  
  const RestaurantDetailScreen({
    super.key,
    required this.merchantId,
    required this.merchantName,
  });

  @override
  State<RestaurantDetailScreen> createState() => _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState extends State<RestaurantDetailScreen> {
  List<Product> _products = [];
  bool _loading = true;
  final Map<int, int> _cart = {};

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    try {
      final data = await apiService.fetchProducts(merchantId: widget.merchantId);
      setState(() {
        _products = (data as List).map((j) => Product.fromJson(j)).toList();
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  void _addToCart(Product product) {
    setState(() {
      _cart[product.id!] = (_cart[product.id!] ?? 0) + 1;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added ${product.name} to cart'),
        backgroundColor: AppTheme.successGreen,
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  int get _cartTotal {
    return _cart.values.fold(0, (sum, qty) => sum + qty);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          // Hero Section
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: Colors.white,
            leading: IconButton(
              icon: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.arrow_back, color: AppTheme.deepNavy),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppTheme.crimsonRed.withOpacity(0.3), AppTheme.royalBlue.withOpacity(0.3)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.restaurant,
                        size: 80,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ),
                  // Gradient Overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.transparent, Colors.white],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.6, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Restaurant Info
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.merchantName,
                    style: AppTheme.display.copyWith(fontSize: 28),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.star, color: AppTheme.sunsetOrange, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        '4.8',
                        style: AppTheme.title.copyWith(fontSize: 16),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '(2.5k reviews)',
                        style: AppTheme.caption,
                      ),
                      const SizedBox(width: 16),
                      const Icon(Icons.access_time, color: Colors.grey, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        '15-20 min',
                        style: AppTheme.caption,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.vibrantGreen.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.delivery_dining, size: 16, color: AppTheme.vibrantGreen),
                            const SizedBox(width: 4),
                            Text(
                              'Rs. 40 delivery',
                              style: AppTheme.caption.copyWith(
                                color: AppTheme.vibrantGreen,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.lightGrey,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Min. order Rs. 200',
                          style: AppTheme.caption.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Menu Section Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: Text(
                'Menu',
                style: AppTheme.headline.copyWith(fontSize: 20),
              ),
            ),
          ),

          // Menu Items
          _loading
              ? SliverFillRemaining(
                  child: Center(
                    child: Shimmer.fromColors(
                      baseColor: Colors.grey[300]!,
                      highlightColor: Colors.grey[100]!,
                      child: ListView.builder(
                        itemCount: 5,
                        itemBuilder: (_, __) => ListTile(
                          leading: Container(width: 80, height: 80, color: Colors.white),
                          title: Container(width: 100, height: 16, color: Colors.white),
                          subtitle: Container(width: 150, height: 12, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                )
              : _products.isEmpty
                  ? const SliverFillRemaining(
                      child: Center(child: Text('No menu items available')),
                    )
                  : SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (ctx, i) {
                          final product = _products[i];
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppTheme.lightGrey),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  // Image
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                                        ? CachedNetworkImage(
                                            imageUrl: product.imageUrl!,
                                            width: 80,
                                            height: 80,
                                            fit: BoxFit.cover,
                                            placeholder: (_, __) => Container(
                                              color: AppTheme.lightGrey,
                                              child: const Center(
                                                child: CircularProgressIndicator(),
                                              ),
                                            ),
                                            errorWidget: (_, __, ___) => Container(
                                              color: AppTheme.lightGrey,
                                              child: const Icon(Icons.fastfood, color: Colors.grey),
                                            ),
                                          )
                                        : Container(
                                            width: 80,
                                            height: 80,
                                            color: AppTheme.lightGrey,
                                            child: const Icon(Icons.fastfood, color: Colors.grey),
                                          ),
                                  ),
                                  const SizedBox(width: 16),
                                  // Info
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product.name,
                                          style: AppTheme.title.copyWith(fontSize: 16),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          product.description,
                                          style: AppTheme.caption,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Rs. ${product.price}',
                                          style: AppTheme.title.copyWith(
                                            color: AppTheme.crimsonRed,
                                            fontSize: 18,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Add Button
                                  ElevatedButton(
                                    onPressed: () => _addToCart(product),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.crimsonRed,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                    ),
                                    child: const Text('ADD'),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                        childCount: _products.length,
                      ),
                    ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      
      // Floating Cart Button
      floatingActionButton: _cartTotal > 0
          ? FloatingActionButton.extended(
              onPressed: () {
                // Navigate to cart
              },
              backgroundColor: AppTheme.vibrantGreen,
              icon: const Icon(Icons.shopping_cart),
              label: Text(
                '$_cartTotal items • View Cart',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            )
          : null,
    );
  }
}
