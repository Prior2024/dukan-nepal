import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/product.dart';
import '../../theme.dart';
import 'merchant_list.dart';

class CustomerDashboard extends StatefulWidget {
  const CustomerDashboard({super.key});

  @override
  State<CustomerDashboard> createState() => _CustomerDashboardState();
}

class _CustomerDashboardState extends State<CustomerDashboard> {
  int _currentIndex = 0;
  final Map<int, int> _cart = {};
  final Map<int, Product> _productDetails = {};
  Timer? _statusPoller;

  @override
  void dispose() {
    _statusPoller?.cancel();
    super.dispose();
  }

  void _onMerchantSelected(int id, String name) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CustomerProductsScreen(
          merchantId: id,
          merchantName: name,
          onAddToCart: _addToCart,
        ),
      ),
    );
  }

  void _addToCart(Product p) {
    if (p.stock <= 0) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Currently Out of Stock!"))
       );
       return;
    }
    setState(() {
      _cart[p.id!] = (_cart[p.id] ?? 0) + 1;
      _productDetails[p.id!] = p;
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('✅ ${p.name} added to basket'),
      backgroundColor: AppTheme.crimsonRed,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  void _startTracking(int orderId) {
    _statusPoller?.cancel();
    _statusPoller = Timer.periodic(const Duration(seconds: 10), (timer) async {
       try {
         final order = await apiService.pollOrderStatus(orderId);
         if (order != null && order['status'] == 'accepted' && mounted) {
           timer.cancel();
           _showAcceptedNotification(order);
         }
       } catch (_) {}
    });
  }

  void _showAcceptedNotification(dynamic order) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("🎉", style: TextStyle(fontSize: 60)),
            const Text(
              "ORDER ACCEPTED!",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: AppTheme.royalBlue,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              "The merchant is preparing your items. Get ready!",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.celebration),
                label: const Text("GREAT!"),
              ),
            ),
          ],
        ),
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      MerchantListScreen(onMerchantSelected: _onMerchantSelected),
      CustomerCartScreen(
        cart: _cart,
        productDetails: _productDetails,
        onRemove: (id) => setState(() => _cart.remove(id)),
        onClear: () { setState(() => _cart.clear()); },
        onOrderPlaced: _startTracking,
      ),
      const CustomerOrdersScreen(),
    ];

    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        indicatorColor: AppTheme.crimsonRed.withOpacity(0.1),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.store),
            selectedIcon: Icon(Icons.store, color: AppTheme.crimsonRed),
            label: 'Shops',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart),
            selectedIcon: Icon(Icons.shopping_cart, color: AppTheme.crimsonRed),
            label: 'Basket',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt),
            selectedIcon: Icon(Icons.receipt, color: AppTheme.crimsonRed),
            label: 'Orders',
          ),
        ],
      ),
    );
  }
}

class CustomerProductsScreen extends StatefulWidget {
  final int? merchantId;
  final String merchantName;
  final Function(Product) onAddToCart;
  const CustomerProductsScreen({
    super.key,
    this.merchantId,
    required this.merchantName,
    required this.onAddToCart,
  });
  
  @override
  State<CustomerProductsScreen> createState() => _CustomerProductsScreenState();
}

class _CustomerProductsScreenState extends State<CustomerProductsScreen> {
  List<Product> _ps = [];
  bool _l = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final data = await apiService.fetchProducts(merchantId: widget.merchantId);
      setState(() {
        _ps = (data as List).map((j) => Product.fromJson(j)).toList();
        _l = false;
      });
    } catch (_) { if(mounted) setState(() => _l = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.merchantName),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil('/', (r) => false),
          ),
        ],
      ),
      body: _l
        ? const Center(child: CircularProgressIndicator())
        : _ps.isEmpty
          ? const Center(child: Text("No products available"))
          : GridView.builder(
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.68,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: _ps.length,
        itemBuilder: (ctx, i) => Card(
          elevation: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  child: _ps[i].imageUrl != null
                    ? Image.network(
                        _ps[i].imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_,__,___) => Container(
                          color: AppTheme.lightGrey,
                          child: const Icon(Icons.fastfood, color: Colors.grey, size: 40),
                        ),
                      )
                    : Container(
                        color: AppTheme.lightGrey,
                        child: const Icon(Icons.fastfood, color: Colors.grey, size: 40),
                      ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _ps[i].name,
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Rs. ${_ps[i].price}",
                      style: const TextStyle(
                        color: AppTheme.crimsonRed,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.delivery_dining, size: 14, color: Colors.blueGrey),
                        Text(
                          " Rs. ${_ps[i].deliveryCharge}",
                          style: const TextStyle(fontSize: 10, color: Colors.blueGrey),
                        ),
                        const Spacer(),
                        Text(
                          "Stock: ${_ps[i].stock}",
                          style: const TextStyle(fontSize: 10, color: Colors.grey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton.icon(
                        onPressed: () => widget.onAddToCart(_ps[i]),
                        icon: const Icon(Icons.add_shopping_cart, size: 18),
                        label: const Text("ADD"),
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class CustomerCartScreen extends StatefulWidget {
  final Map<int, int> cart;
  final Map<int, Product> productDetails;
  final Function(int) onRemove;
  final VoidCallback onClear;
  final Function(int) onOrderPlaced;
  
  const CustomerCartScreen({
    super.key,
    required this.cart,
    required this.productDetails,
    required this.onRemove,
    required this.onClear,
    required this.onOrderPlaced,
  });
  
  @override
  State<CustomerCartScreen> createState() => _CustomerCartScreenState();
}

class _CustomerCartScreenState extends State<CustomerCartScreen> {
  bool _placing = false;

  double get total {
    double sum = 0;
    widget.cart.forEach((id, qty) {
      sum += (widget.productDetails[id]!.price + widget.productDetails[id]!.deliveryCharge) * qty;
    });
    return sum;
  }

  void _checkout() async {
    if (widget.cart.isEmpty) return;
    setState(() => _placing = true);
    try {
      final pid = widget.cart.keys.first;
      final mid = widget.productDetails[pid]!.merchantId;
      final res = await apiService.createOrder({
        'merchant_id': mid,
        'items': widget.cart.entries.map((e) => {
          'product_id': e.key,
          'quantity': e.value,
        }).toList(),
        'total': total,
        'delivery_address': "Kathmandu, Nepal",
      });
      widget.onOrderPlaced(res.data['id']);
      widget.onClear();
      if (mounted) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: const Row(
              children: [
                Icon(Icons.thumb_up, color: AppTheme.royalBlue),
                SizedBox(width: 8),
                Text("Order Success!"),
              ],
            ),
            content: const Text("Merchant has been notified. They will start preparing shortly."),
            actions: [
              TextButton.icon(
                onPressed: ()=>Navigator.pop(context),
                icon: const Icon(Icons.done_all),
                label: const Text("GOT IT"),
              ),
            ],
          ),
        );
      }
    } catch (_) {
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to place order. Try again."))
        );
      }
    }
    finally { if(mounted) setState(() => _placing = false); }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cart.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Row(
            children: [
              Icon(Icons.shopping_cart, size: 24),
              SizedBox(width: 8),
              Text("My Basket"),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.home),
              onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil('/', (r) => false),
            ),
          ],
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.shopping_cart, size: 80, color: Colors.grey),
              const SizedBox(height: 16),
              const Text(
                "Your basket is empty",
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }
    
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.shopping_cart, size: 24),
            SizedBox(width: 8),
            Text("Review & Order"),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil('/', (r) => false),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: widget.cart.entries.map((e) {
                final p = widget.productDetails[e.key]!;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: 45,
                        height: 45,
                        color: AppTheme.lightGrey,
                        child: p.imageUrl != null
                          ? Image.network(p.imageUrl!, fit: BoxFit.cover)
                          : const Icon(Icons.fastfood, size: 20),
                      ),
                    ),
                    title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text("Qty: ${e.value} • Rs. ${p.price * e.value}"),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                      onPressed: () => widget.onRemove(e.key),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(32, 24, 32, 48),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Order Total",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      "Rs. $total",
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.crimsonRed,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton.icon(
                    onPressed: _placing ? null : _checkout,
                    icon: _placing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.bolt, color: Colors.white),
                    label: Text(_placing ? "PROCESSING..." : "CONFIRM ORDER NOW"),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class CustomerOrdersScreen extends StatefulWidget {
  const CustomerOrdersScreen({super.key});
  @override
  State<CustomerOrdersScreen> createState() => _CustomerOrdersScreenState();
}

class _CustomerOrdersScreenState extends State<CustomerOrdersScreen> {
  List<dynamic> _orders = [];
  bool _l = true;
  
  @override
  void initState() { super.initState(); _load(); }
  
  Future<void> _load() async {
    try {
      final data = await apiService.fetchOrders();
      setState(() { _orders = data.reversed.toList(); _l = false; });
    } catch (_) { if(mounted) setState(() => _l = false); }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.receipt, size: 24),
            SizedBox(width: 8),
            Text("My Orders"),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil('/', (r) => false),
          ),
        ],
      ),
      body: _l
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
          onRefresh: _load,
          child: _orders.isEmpty
            ? const Center(child: Text("No orders found"))
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _orders.length,
                itemBuilder: (ctx, i) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _orders[i]['status'] == 'accepted'
                        ? Colors.green.withOpacity(0.1)
                        : Colors.orange.withOpacity(0.1),
                      child: Icon(
                        _orders[i]['status'] == 'accepted'
                          ? Icons.check_circle
                          : Icons.access_time,
                        color: _orders[i]['status'] == 'accepted'
                          ? Colors.green
                          : Colors.orange,
                      ),
                    ),
                    title: Text(
                      "Order #${_orders[i]['id']}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text("Status: ${_orders[i]['status'].toUpperCase()}"),
                    trailing: Text(
                      "Rs. ${_orders[i]['total']}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.royalBlue,
                      ),
                    ),
                  ),
                ),
              ),
        ),
    );
  }
}
