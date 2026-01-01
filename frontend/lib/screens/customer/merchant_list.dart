import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../theme.dart';

class MerchantListScreen extends StatefulWidget {
  final Function(int merchantId, String name) onMerchantSelected;
  const MerchantListScreen({super.key, required this.onMerchantSelected});

  @override
  State<MerchantListScreen> createState() => _MerchantListScreenState();
}

class _MerchantListScreenState extends State<MerchantListScreen> {
  List<dynamic> _merchants = [];
  List<dynamic> _filtered = [];
  bool _isLoading = true;
  String _searchQuery = "";
  String _selectedCategory = "All";

  final List<String> _categories = [
    "All",
    "Food",
    "Grocery",
    "Pharmacy",
    "Liquor",
    "Bakery",
    "Electronics"
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await apiService.fetchMerchants();
      setState(() {
         _merchants = data;
         _applyFilters();
         _isLoading = false;
      });
    } catch (_) { if(mounted) setState(() => _isLoading = false); }
  }

  void _applyFilters() {
    setState(() {
      _filtered = _merchants.where((m) {
        final name = (m['name'] as String).toLowerCase();
        final matchesSearch = name.contains(_searchQuery.toLowerCase());
        final matchesCat = _selectedCategory == "All" ||
          (m['store_category'] ?? "General") == _selectedCategory;
        return matchesSearch && matchesCat;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            floating: true,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(gradient: AppTheme.nepalGradient),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Text(
                      "Dukan Nepal 🇳🇵",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                    Text(
                      "Quality from local merchants",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.swap_horiz, color: Colors.white, size: 28),
                onPressed: () async {
                   await apiService.setSessionRole('merchant');
                   Navigator.of(context).pushNamedAndRemoveUntil('/', (r) => false);
                },
                tooltip: "Become a Seller",
              ),
              IconButton(
                icon: const Icon(Icons.account_circle, color: Colors.white),
                onPressed: () async {
                    await apiService.clearToken();
                    Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil('/', (r) => false);
                },
                tooltip: "Logout",
              ),
              const SizedBox(width: 16),
            ],
          ),
          
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
              child: TextField(
                onChanged: (v) {
                  setState(() => _searchQuery = v);
                  _applyFilters();
                },
                decoration: InputDecoration(
                  hintText: "Search restaurants or shops...",
                  prefixIcon: const Icon(Icons.search, color: AppTheme.royalBlue),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.all(20),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: SizedBox(
              height: 60,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _categories.length,
                itemBuilder: (ctx, i) {
                  bool isSel = _selectedCategory == _categories[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: ChoiceChip(
                      label: Text(_categories[i]),
                      selected: isSel,
                      onSelected: (s) {
                        setState(() => _selectedCategory = _categories[i]);
                        _applyFilters();
                      },
                      selectedColor: AppTheme.royalBlue,
                      labelStyle: TextStyle(
                        color: isSel ? Colors.white : Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(26, 24, 24, 16),
              child: Text(
                "Nearby Shops 📍",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.royalBlue,
                ),
              ),
            ),
          ),

          _isLoading 
            ? const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
            : _filtered.isEmpty
              ? const SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.store, size: 80, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          "No shops found",
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.75,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) {
                        final m = _filtered[i];
                        return GestureDetector(
                          onTap: () => widget.onMerchantSelected(m['id'], m['name']),
                          child: Card(
                            elevation: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CircleAvatar(
                                    radius: 38,
                                    backgroundColor: AppTheme.lightGrey,
                                    child: Text(
                                      m['name'][0].toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 36,
                                        fontWeight: FontWeight.w900,
                                        color: AppTheme.crimsonRed,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    m['name'],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    m['address'] ?? "Kathmandu",
                                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [
                                      Icon(Icons.star, color: Colors.amber, size: 16),
                                      Text(
                                        " 4.9 ",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                      Text(
                                        "• 15 min",
                                        style: TextStyle(
                                          color: Colors.blueGrey,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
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
    );
  }
}
