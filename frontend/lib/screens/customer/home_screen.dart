import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:badges/badges.dart' as badges;
import '../../services/api_service.dart';
import '../../theme.dart';
import 'restaurant_detail_screen.dart';
import 'cart_screen.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  List<dynamic> _merchants = [];
  List<dynamic> _filtered = [];
  bool _loading = true;
  String _selectedCategory = 'All';
  int _cartCount = 0;

  final List<Map<String, dynamic>> _categories = [
    {'name': 'All', 'icon': Icons.apps},
    {'name': 'Restaurant', 'icon': Icons.restaurant},
    {'name': 'Grocery', 'icon': Icons.local_grocery_store},
    {'name': 'Pharmacy', 'icon': Icons.local_pharmacy},
    {'name': 'Bakery', 'icon': Icons.bakery_dining},
    {'name': 'Liquor', 'icon': Icons.liquor},
  ];

  @override
  void initState() {
    super.initState();
    _loadMerchants();
  }

  Future<void> _loadMerchants() async {
    try {
      final data = await apiService.fetchMerchants();
      setState(() {
        _merchants = data;
        _applyFilter();
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  void _applyFilter() {
    setState(() {
      if (_selectedCategory == 'All') {
        _filtered = _merchants;
      } else {
        _filtered = _merchants
            .where((m) => (m['store_category'] ?? 'General') == _selectedCategory)
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            floating: true,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.white,
            expandedHeight: 120,
            flexibleSpace: FlexibleSpaceBar(
              title: null,
              background: Padding(
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Deliver to',
                      style: AppTheme.caption,
                    ),
                    Row(
                      children: [
                        const Icon(Icons.place, color: AppTheme.vibrantGreen, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          'Thamel, Kathmandu',
                          style: AppTheme.title.copyWith(fontSize: 16),
                        ),
                        const Icon(Icons.keyboard_arrow_down, size: 20),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.swap_horiz, color: AppTheme.royalBlue),
                onPressed: () async {
                  await apiService.setSessionRole('merchant');
                  if (context.mounted) {
                    Navigator.of(context).pushReplacementNamed('/');
                  }
                },
                tooltip: 'Switch to Merchant',
              ),
              IconButton(
                icon: const Icon(Icons.search, color: AppTheme.deepNavy),
                onPressed: () {},
              ),
              badges.Badge(
                badgeContent: Text(
                  '$_cartCount',
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
                showBadge: _cartCount > 0,
                child: IconButton(
                  icon: const Icon(Icons.shopping_cart, color: AppTheme.deepNavy),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CartScreen()),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),

          // Category Pills
          SliverToBoxAdapter(
            child: SizedBox(
              height: 60,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _categories.length,
                itemBuilder: (ctx, i) {
                  final cat = _categories[i];
                  final isSelected = _selectedCategory == cat['name'];
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: ChoiceChip(
                      label: Row(
                        children: [
                          Icon(
                            cat['icon'] as IconData,
                            size: 18,
                            color: isSelected ? Colors.white : AppTheme.deepNavy,
                          ),
                          const SizedBox(width: 8),
                          Text(cat['name'] as String),
                        ],
                      ),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() => _selectedCategory = cat['name'] as String);
                        _applyFilter();
                      },
                      selectedColor: AppTheme.crimsonRed,
                      backgroundColor: AppTheme.lightGrey,
                      labelStyle: GoogleFonts.inter(
                        color: isSelected ? Colors.white : AppTheme.deepNavy,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Section Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: Row(
                children: [
                  Text(
                    'Popular Restaurants',
                    style: AppTheme.headline.copyWith(fontSize: 20),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {},
                    child: const Text('See all'),
                  ),
                ],
              ),
            ),
          ),

          // Restaurant Grid
          _loading
              ? const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              : _filtered.isEmpty
                  ? SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.store, size: 80, color: Colors.grey),
                            const SizedBox(height: 16),
                            Text(
                              'No restaurants found',
                              style: AppTheme.body.copyWith(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverGrid(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.75,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (ctx, i) {
                            final merchant = _filtered[i];
                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => RestaurantDetailScreen(
                                      merchantId: merchant['id'],
                                      merchantName: merchant['name'],
                                    ),
                                  ),
                                );
                              },
                              child: Card(
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Image
                                    Expanded(
                                      flex: 3,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: AppTheme.lightGrey,
                                          borderRadius: const BorderRadius.vertical(
                                            top: Radius.circular(16),
                                          ),
                                        ),
                                        child: Center(
                                          child: Icon(
                                            FoodIcons.get(merchant['store_category'] ?? 'Restaurant'),
                                            size: 50,
                                            color: AppTheme.crimsonRed,
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Info
                                    Expanded(
                                      flex: 2,
                                      child: Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              merchant['name'],
                                              style: AppTheme.title.copyWith(fontSize: 14),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.star,
                                                  size: 14,
                                                  color: AppTheme.sunsetOrange,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  '4.8',
                                                  style: AppTheme.caption.copyWith(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                const Icon(
                                                  Icons.access_time,
                                                  size: 14,
                                                  color: Colors.grey,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  '15-20 min',
                                                  style: AppTheme.caption,
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                          childCount: _filtered.length,
                        ),
                      ),
                    ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      
      // Bottom Navigation
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        indicatorColor: AppTheme.crimsonRed.withOpacity(0.1),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: AppTheme.crimsonRed),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_outlined),
            selectedIcon: Icon(Icons.receipt, color: AppTheme.crimsonRed),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: AppTheme.crimsonRed),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
