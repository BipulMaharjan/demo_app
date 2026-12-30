import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:motion_tab_bar_v2/motion-tab-bar.dart';
import 'package:motion_tab_bar_v2/motion-tab-controller.dart';
import 'package:provider/provider.dart';
import 'package:project_demo/model/product_model.dart';
import 'package:project_demo/profile_screen.dart';
import 'package:project_demo/view/add_product.dart';
import 'package:project_demo/view/home_screen.dart';
import 'package:project_demo/viewmodel/product_view_model.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  MotionTabBarController? _motionTabBarController;

  // Modern Blue Theme
  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color backgroundColor = Color(0xFFF8FAFC);
  static const Color unselectedColor = Color(0xFF94A3B8);

  @override
  void initState() {
    super.initState();

    _motionTabBarController = MotionTabBarController(
      initialIndex: 0,
      length: 4,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _motionTabBarController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      // Floating Action Button
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        tooltip: 'Add Product',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddProductScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: MotionTabBar(
        controller: _motionTabBarController,
        initialSelectedTab: "Home",
        labels: const [
          "Home",
          "Search",
          "Notifications",
          "Profile",
        ],
        icons: const [
          Icons.home_rounded,
          Icons.search_rounded,
          Icons.notifications_rounded,
          Icons.person_rounded,
        ],

        // Navigation settings
        tabSize: 50,
        tabBarHeight: 65,
        useSafeArea: true,
        labelAlwaysVisible: false,

        // Label styling
        textStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: primaryBlue,
        ),

        // Icon styling
        tabIconSize: 26,
        tabIconSelectedSize: 30,
        tabIconColor: unselectedColor,
        tabIconSelectedColor: primaryBlue,

        // Colors
        tabSelectedColor: const Color(0xFFEFF6FF),
        tabBarColor: Colors.white,

        // Selection callback
        onTabItemSelected: (int index) {
          setState(() {
            _motionTabBarController!.index = index;
          });
        },
      ),

      // Screen Navigation
      body: TabBarView(
        controller: _motionTabBarController,
        physics: const NeverScrollableScrollPhysics(),
        children: const [
          // 1. Home Screen
          HomeScreen(),

          // 2. Search Screen
          DashboardSearchTab(),

          // 3. Notifications Screen
          DashboardNotificationsTab(),

          // 4. Profile Screen
          ProfileScreen(),
        ],
      ),
    );
  }
}

class DashboardSearchTab extends StatefulWidget {
  const DashboardSearchTab({super.key});

  @override
  State<DashboardSearchTab> createState() => _DashboardSearchTabState();
}

class _DashboardSearchTabState extends State<DashboardSearchTab> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _selectedFilter = 'All';

  static const Color primaryBlue = Color(0xFF2563EB);
  final List<String> _filters = const ['All', 'Under Rs. 500', 'Rs. 500+'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ProductModel> _filterProducts(List<ProductModel> products) {
    return products.where((product) {
      final matchesQuery = _query.isEmpty ||
          product.name.toLowerCase().contains(_query.toLowerCase()) ||
          product.description.toLowerCase().contains(_query.toLowerCase());

      final matchesPrice = switch (_selectedFilter) {
        'Under Rs. 500' => product.price < 500,
        'Rs. 500+' => product.price >= 500,
        _ => true,
      };

      return matchesQuery && matchesPrice;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Search Products',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: Consumer<ProductViewModel>(
        builder: (context, productVM, child) {
          final allProducts = productVM.allProducts ?? [];
          final filtered = _filterProducts(allProducts);

          return Column(
            children: [
              // Search input
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _query = value.trim();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search by product name or description...',
                    prefixIcon: const Icon(Icons.search, color: primaryBlue),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _query = '';
                              });
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: primaryBlue),
                    ),
                  ),
                ),
              ),

              // Price Filter Chips
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _filters.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final filter = _filters[index];
                    final selected = _selectedFilter == filter;
                    return ChoiceChip(
                      label: Text(filter),
                      selected: selected,
                      selectedColor: const Color(0xFFEFF6FF),
                      labelStyle: TextStyle(
                        color: selected ? primaryBlue : Colors.black87,
                        fontWeight:
                            selected ? FontWeight.bold : FontWeight.normal,
                      ),
                      side: BorderSide(
                        color: selected ? primaryBlue : Colors.grey.shade300,
                      ),
                      onSelected: (_) {
                        setState(() {
                          _selectedFilter = filter;
                        });
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 8),

              // Results
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 60,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              allProducts.isEmpty
                                  ? 'No products available yet'
                                  : 'No matching products found',
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final product = filtered[index];
                          return Card(
                            elevation: 1.5,
                            color: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: product.imageUrl.startsWith('http')
                                    ? CachedNetworkImage(
                                        height: 50,
                                        width: 50,
                                        fit: BoxFit.cover,
                                        imageUrl: product.imageUrl.toString(),
                                        placeholder: (context, url) =>
                                            const SizedBox(
                                          height: 50,
                                          width: 50,
                                          child: Center(
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          ),
                                        ),
                                        errorWidget: (context, url, error) =>
                                            const SizedBox(
                                          height: 50,
                                          width: 50,
                                          child: Icon(Icons.error),
                                        ),
                                      )
                                    : Container(
                                        height: 50,
                                        width: 50,
                                        color: const Color(0xFFEFF6FF),
                                        child: const Icon(
                                          Icons.shopping_bag_outlined,
                                          color: primaryBlue,
                                        ),
                                      ),
                              ),
                              title: Text(
                                product.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                product.description,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: Text(
                                'Rs. ${product.price.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: primaryBlue,
                                ),
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        AddProductScreen(product: product),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class DashboardNotificationsTab extends StatefulWidget {
  const DashboardNotificationsTab({super.key});

  @override
  State<DashboardNotificationsTab> createState() =>
      _DashboardNotificationsTabState();
}

class _DashboardNotificationsTabState extends State<DashboardNotificationsTab> {
  static const Color primaryBlue = Color(0xFF2563EB);

  final List<_NotificationItem> _notifications = [
    _NotificationItem(
      title: 'Welcome to Product Dashboard',
      message: 'Swipe left on any product card in Home to edit or delete it.',
      time: 'Just now',
      icon: Icons.tips_and_updates_outlined,
      isUnread: true,
    ),
    _NotificationItem(
      title: 'Firestore Sync Active',
      message: 'Your product catalog is connected with Cloud Firestore.',
      time: 'Today',
      icon: Icons.cloud_done_outlined,
      isUnread: true,
    ),
    _NotificationItem(
      title: 'Quick Add Available',
      message: 'Use the + button at the bottom right to add a new product.',
      time: 'Earlier',
      icon: Icons.add_circle_outline,
      isUnread: false,
    ),
  ];

  void _markAllRead() {
    setState(() {
      for (final item in _notifications) {
        item.isUnread = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _notifications.where((n) => n.isUnread).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: _markAllRead,
              child: const Text(
                'Mark all read',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _notifications.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = _notifications[index];
          return Card(
            elevation: item.isUnread ? 2 : 0.5,
            color: item.isUnread ? Colors.white : Colors.grey.shade50,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: item.isUnread
                    ? primaryBlue.withValues(alpha: 0.25)
                    : Colors.grey.shade200,
              ),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: CircleAvatar(
                backgroundColor: item.isUnread
                    ? const Color(0xFFEFF6FF)
                    : Colors.grey.shade200,
                child: Icon(
                  item.icon,
                  color: item.isUnread ? primaryBlue : Colors.grey.shade600,
                ),
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      style: TextStyle(
                        fontWeight:
                            item.isUnread ? FontWeight.bold : FontWeight.w600,
                      ),
                    ),
                  ),
                  if (item.isUnread)
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: primaryBlue,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.message),
                    const SizedBox(height: 6),
                    Text(
                      item.time,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              onTap: () {
                setState(() {
                  item.isUnread = false;
                });
              },
            ),
          );
        },
      ),
    );
  }
}

class _NotificationItem {
  final String title;
  final String message;
  final String time;
  final IconData icon;
  bool isUnread;

  _NotificationItem({
    required this.title,
    required this.message,
    required this.time,
    required this.icon,
    required this.isUnread,
  });
}
