import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/api_service.dart';
import '../../models/product.dart';
import '../../theme.dart';
import '../welcome_screen.dart';

class MerchantDashboard extends StatefulWidget {
  const MerchantDashboard({super.key});

  @override
  State<MerchantDashboard> createState() => _MerchantDashboardState();
}

class _MerchantDashboardState extends State<MerchantDashboard> {
  int _currentIndex = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.softGray,
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          MerchantOverviewScreen(),
          MerchantMenuScreen(),
          MerchantOrdersScreen(),
          MerchantProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        indicatorColor: AppTheme.crimsonRed.withOpacity(0.1),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard, color: AppTheme.crimsonRed),
            label: 'Overview',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_outlined),
            selectedIcon: Icon(Icons.restaurant_menu, color: AppTheme.crimsonRed),
            label: 'Menu',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long, color: AppTheme.crimsonRed),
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

class MerchantOverviewScreen extends StatelessWidget {
  const MerchantOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 120,
          floating: true,
          pinned: true,
          backgroundColor: Colors.white,
          flexibleSpace: FlexibleSpaceBar(
            title: Text(
              'Business Overview',
              style: AppTheme.headline.copyWith(fontSize: 20),
            ),
            background: Container(color: Colors.white),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.swap_horiz, color: AppTheme.royalBlue),
              onPressed: () async {
                await apiService.setSessionRole('customer');
                if (context.mounted) {
                   Navigator.of(context).pushReplacementNamed('/');
                }
              },
              tooltip: 'Switch to Customer',
            ),
          ],
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  childAspectRatio: 1.5,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: [
                    _buildStatCard('Active Orders', '5', Icons.pending_actions, Colors.orange),
                    _buildStatCard('Today\'s Revenue', 'Rs. 4,500', Icons.payments, Colors.green),
                    _buildStatCard('New Reviews', '12', Icons.star, Colors.blue),
                    _buildStatCard('Menu Items', '24', Icons.menu_book, Colors.purple),
                  ],
                ),
                const SizedBox(height: 32),
                Text('Recent Orders', style: AppTheme.title),
                const SizedBox(height: 16),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 3,
                  itemBuilder: (context, index) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: AppTheme.lightGrey,
                          child: Icon(Icons.shopping_bag, color: AppTheme.royalBlue),
                        ),
                        title: Text('Order #1234$index'),
                        subtitle: const Text('2 items • Rs. 540'),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'PREPARING',
                            style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 10),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const Spacer(),
            Text(value, style: AppTheme.title.copyWith(fontSize: 18)),
            Text(title, style: AppTheme.caption),
          ],
        ),
      ),
    );
  }
}

class MerchantMenuScreen extends StatefulWidget {
  const MerchantMenuScreen({super.key});

  @override
  State<MerchantMenuScreen> createState() => _MerchantMenuScreenState();
}

class _MerchantMenuScreenState extends State<MerchantMenuScreen> {
  List<Product> _products = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMenu();
  }

  Future<void> _loadMenu() async {
    try {
      final user = await apiService.getUserInfo();
      final data = await apiService.fetchProducts(merchantId: user['id']);
      if (mounted) {
        setState(() {
          _products = (data as List).map((j) => Product.fromJson(j)).toList();
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showProductSheet([Product? product]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ProductActionSheet(
        product: product,
        onSuccess: _loadMenu,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.softGray,
      appBar: AppBar(
        title: const Text('Menu Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle, color: AppTheme.crimsonRed, size: 28),
            onPressed: () => _showProductSheet(),
          ),
        ],
      ),
      body: _loading 
        ? const Center(child: CircularProgressIndicator())
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _products.length,
            itemBuilder: (ctx, i) {
              final p = _products[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: p.imageUrl != null && p.imageUrl!.isNotEmpty
                        ? Image.network(p.imageUrl!, width: 60, height: 60, fit: BoxFit.cover, errorBuilder: (c,e,s)=>const Icon(Icons.fastfood))
                        : Container(width: 60, height: 60, color: AppTheme.lightGrey, child: const Icon(Icons.fastfood)),
                  ),
                  title: Text(p.name, style: AppTheme.title.copyWith(fontSize: 16)),
                  subtitle: Text('Rs. ${p.price} • ${p.stock} in stock'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        onPressed: () => _showProductSheet(p),
                      ),
                      Switch(
                        value: true,
                        onChanged: (v) {},
                        activeColor: AppTheme.vibrantGreen,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
    );
  }
}

class ProductActionSheet extends StatefulWidget {
  final Product? product;
  final VoidCallback onSuccess;
  
  const ProductActionSheet({super.key, this.product, required this.onSuccess});

  @override
  State<ProductActionSheet> createState() => _ProductActionSheetState();
}

class _ProductActionSheetState extends State<ProductActionSheet> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _imageController = TextEditingController();
  String _selectedCategory = 'Restaurant';
  String _selectedIconKey = 'Restaurant';
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameController.text = widget.product!.name;
      _priceController.text = widget.product!.price.toString();
      _stockController.text = widget.product!.stock.toString();
      _imageController.text = widget.product!.imageUrl ?? '';
      _selectedCategory = widget.product!.category;
    }
  }

  void _save() async {
    if (_nameController.text.isEmpty || _priceController.text.isEmpty) return;
    
    setState(() => _submitting = true);
    try {
       final data = {
         'name': _nameController.text,
         'price': double.parse(_priceController.text),
         'stock': int.parse(_stockController.text.isEmpty ? '0' : _stockController.text),
         'image_url': _imageController.text,
         'category': _selectedCategory,
         'description': 'Freshly prepared ${_nameController.text}',
         'delivery_charge': 40.0,
       };
       
       if (widget.product == null) {
         await apiService.addProduct(data);
       } else {
         await apiService.updateProduct(widget.product!.id!, data);
       }
       
       widget.onSuccess();
       if (mounted) Navigator.pop(context);
    } catch (e) {
       setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24,
        right: 24,
        top: 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.product == null ? 'Add New Product' : 'Edit Product',
                  style: AppTheme.headline.copyWith(fontSize: 20),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Icon Picker
            const Text('Choose Item Icon', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            SizedBox(
              height: 70,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: FoodIcons.items.length,
                itemBuilder: (ctx, i) {
                  final key = FoodIcons.items.keys.elementAt(i);
                  final isSelected = _selectedIconKey == key;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedIconKey = key),
                    child: Container(
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSelected ? AppTheme.crimsonRed : AppTheme.lightGrey,
                        borderRadius: BorderRadius.circular(12),
                        border: isSelected ? Border.all(color: AppTheme.crimsonRed, width: 2) : null,
                      ),
                      child: Icon(
                        FoodIcons.items[key],
                        color: isSelected ? Colors.white : AppTheme.deepNavy,
                      ),
                    ),
                  );
                },
              ),
            ),
            
            const SizedBox(height: 24),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Item Name', prefixIcon: Icon(Icons.fastfood)),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Price (Rs.)', prefixIcon: Icon(Icons.attach_money)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _stockController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Stock', prefixIcon: Icon(Icons.inventory_2)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _imageController,
              decoration: const InputDecoration(labelText: 'Image URL (optional)', prefixIcon: Icon(Icons.image)),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _submitting ? null : _save,
                child: _submitting 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(widget.product == null ? 'ADD TO MENU' : 'UPDATE ITEM'),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class MerchantOrdersScreen extends StatelessWidget {
  const MerchantOrdersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.softGray,
      appBar: AppBar(title: const Text('Live Orders')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.receipt_long, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            Text('No active orders', style: AppTheme.body.copyWith(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class MerchantProfileScreen extends StatelessWidget {
  const MerchantProfileScreen({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.softGray,
      appBar: AppBar(title: const Text('Store Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 50,
              backgroundColor: Colors.white,
              child: Icon(Icons.store, size: 50, color: AppTheme.royalBlue),
            ),
            const SizedBox(height: 16),
            Text('My Store Name', style: AppTheme.headline),
            const SizedBox(height: 32),
            _buildProfileItem(Icons.location_on, 'Store Location', 'Thamel, Kathmandu'),
            _buildProfileItem(Icons.phone, 'Contact', '9800000001'),
            _buildProfileItem(Icons.category, 'Category', 'Restaurant'),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () async {
                  await apiService.clearToken();
                  if (context.mounted) {
                    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                      (r) => false,
                    );
                  }
                },
                icon: const Icon(Icons.logout, color: AppTheme.errorRed),
                label: const Text('Logout', style: TextStyle(color: AppTheme.errorRed)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileItem(IconData icon, String label, String value) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: AppTheme.royalBlue),
        title: Text(label, style: AppTheme.caption),
        subtitle: Text(value, style: AppTheme.title.copyWith(fontSize: 16)),
        trailing: const Icon(Icons.edit, size: 18),
      ),
    );
  }
}
