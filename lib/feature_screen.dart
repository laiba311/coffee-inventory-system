import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:starbucks/provider/starbucks_provider.dart';

class FeatureScreen extends StatefulWidget {
  const FeatureScreen({super.key});

  @override
  State<FeatureScreen> createState() => _FeatureScreenState();
}

class _FeatureScreenState extends State<FeatureScreen>
    with TickerProviderStateMixin {
  late AnimationController _fabController;
  late Animation<double> _fabAnimation;
  bool _isFormOpen = false;

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fabAnimation = CurvedAnimation(
      parent: _fabController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  void _toggleForm() {
    setState(() {
      _isFormOpen = !_isFormOpen;
      if (_isFormOpen) {
        _fabController.forward();
      } else {
        _fabController.reverse();
      }
    });
  }

  void _showSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const SettingsBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDark = provider.isDarkMode;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0D0D0D)
          : const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: isDark
            ? const Color(0xFF1A1A1A)
            : const Color(0xFF00704A),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.storefront,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Starbucks Manager",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  "Inventory System",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.settings_outlined, color: Colors.white),
              onPressed: () => _showSettings(context),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Main Content
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Dashboard Stats
                const DashboardStats(),
                const SizedBox(height: 20),

                // Inventory Management
                const InventorySection(),
                const SizedBox(height: 20),

                // Orders List
                const OrdersListSection(),
                const SizedBox(height: 100),
              ],
            ),
          ),

          // Floating Form
          if (_isFormOpen)
            GestureDetector(
              onTap: _toggleForm,
              child: Container(color: Colors.black.withOpacity(0.5)),
            ),
          if (_isFormOpen)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(_fabAnimation),
                child: AddOrderForm(onClose: _toggleForm),
              ),
            ),
        ],
      ),
      floatingActionButton: ScaleTransition(
        scale: Tween<double>(begin: 1.0, end: 0.8).animate(_fabAnimation),
        child: FloatingActionButton.extended(
          onPressed: _toggleForm,
          backgroundColor: isDark
              ? const Color(0xFF00A86B)
              : const Color(0xFF00704A),
          icon: AnimatedRotation(
            turns: _isFormOpen ? 0.125 : 0,
            duration: const Duration(milliseconds: 300),
            child: Icon(_isFormOpen ? Icons.close : Icons.add),
          ),
          label: Text(_isFormOpen ? 'Close' : 'New Order'),
        ),
      ),
    );
  }
}

// Order Model
class Order {
  String name;
  int quantity;
  bool isSold;
  final String id;

  Order({
    required this.name,
    required this.quantity,
    this.isSold = false,
    required this.id,
  });
}

// Dashboard Stats Widget
class DashboardStats extends StatelessWidget {
  const DashboardStats({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDark = provider.isDarkMode;

    // Calculate pending and sold orders
    int pendingOrders = 0;
    int soldOrders = 0;

    for (var drink in provider.favoriteDrinks) {
      if (drink.contains('|SOLD|')) {
        soldOrders++;
      } else {
        pendingOrders++;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Dashboard Overview",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : const Color(0xFF0D0D0D),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.pending_actions,
                title: "Pending",
                value: "$pendingOrders",
                color: Colors.orange,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.check_circle_outline,
                title: "Sold",
                value: "$soldOrders",
                color: Colors.green,
                isDark: isDark,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;
  final bool isDark;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1A1A1A), const Color(0xFF2A2A2A)]
              : [Colors.white, const Color(0xFFFAFAFA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.3)
                : Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.grey[500] : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF0D0D0D),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// Inventory Section
class InventorySection extends StatelessWidget {
  const InventorySection({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDark = provider.isDarkMode;

    // Total stock from counter
    final totalStock = provider.coffeeCount;

    // Calculate sold quantity from orders
    int soldQuantity = 0;
    for (var drink in provider.favoriteDrinks) {
      if (drink.contains('|SOLD|')) {
        // Extract quantity from order string
        final parts = drink.split('|QTY:');
        if (parts.length > 1) {
          final qtyPart = parts[1].split('|')[0];
          soldQuantity += int.tryParse(qtyPart) ?? 0;
        }
      }
    }

    final remaining = max(0, totalStock - soldQuantity);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1A1A1A), const Color(0xFF2A2A2A)]
              : [const Color(0xFF00704A), const Color(0xFF00A86B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.3)
                : const Color(0xFF00704A).withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Coffee Inventory",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  remaining < 20 ? "Low Stock" : "In Stock",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _InventoryStat(
                icon: Icons.inventory_2_outlined,
                label: "Total Stock",
                value: "$totalStock",
              ),
              _InventoryStat(
                icon: Icons.shopping_bag_outlined,
                label: "Sold",
                value: "$soldQuantity",
              ),
              _InventoryStat(
                icon: Icons.coffee_outlined,
                label: "Remaining",
                value: "$remaining",
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: totalStock > 0 ? remaining / totalStock : 0,
              minHeight: 8,
              backgroundColor: Colors.white.withOpacity(0.3),
              valueColor: AlwaysStoppedAnimation<Color>(
                remaining < 20 ? Colors.red : Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Stock Counter
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Manage Stock",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Row(
                  children: [
                    _buildStockButton(
                      icon: Icons.remove,
                      onPressed: () {
                        if (provider.coffeeCount > 0) {
                          provider.decrementCoffee();
                        }
                      },
                    ),
                    const SizedBox(width: 12),
                    _buildStockButton(
                      icon: Icons.add,
                      onPressed: () {
                        provider.incrementCoffee();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
        ),
      ),
    );
  }
}

class _InventoryStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InventoryStat({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.white70),
        ),
      ],
    );
  }
}

// Orders List Section
class OrdersListSection extends StatelessWidget {
  const OrdersListSection({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDark = provider.isDarkMode;

    // Separate pending and sold orders
    List<MapEntry<int, String>> pendingOrders = [];
    List<MapEntry<int, String>> soldOrders = [];

    for (int i = 0; i < provider.favoriteDrinks.length; i++) {
      if (provider.favoriteDrinks[i].contains('|SOLD|')) {
        soldOrders.add(MapEntry(i, provider.favoriteDrinks[i]));
      } else {
        pendingOrders.add(MapEntry(i, provider.favoriteDrinks[i]));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Orders Management",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : const Color(0xFF0D0D0D),
          ),
        ),
        const SizedBox(height: 16),

        // Pending Orders
        if (pendingOrders.isNotEmpty) ...[
          _SectionHeader(
            title: "Pending Orders",
            count: pendingOrders.length,
            color: Colors.orange,
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: pendingOrders.length,
            itemBuilder: (context, index) {
              return _OrderCard(
                orderData: pendingOrders[index].value,
                index: pendingOrders[index].key,
                isDark: isDark,
                isPending: true,
              );
            },
          ),
          const SizedBox(height: 20),
        ],

        // Sold Orders
        if (soldOrders.isNotEmpty) ...[
          _SectionHeader(
            title: "Sold Orders",
            count: soldOrders.length,
            color: Colors.green,
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: soldOrders.length,
            itemBuilder: (context, index) {
              return _OrderCard(
                orderData: soldOrders[index].value,
                index: soldOrders[index].key,
                isDark: isDark,
                isPending: false,
              );
            },
          ),
        ],

        // Empty State
        if (pendingOrders.isEmpty && soldOrders.isEmpty)
          _EmptyOrdersState(isDark: isDark),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final Color color;
  final bool isDark;

  const _SectionHeader({
    required this.title,
    required this.count,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            color == Colors.orange ? Icons.pending_actions : Icons.check_circle,
            color: color,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : const Color(0xFF0D0D0D),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            "$count",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyOrdersState extends StatelessWidget {
  final bool isDark;

  const _EmptyOrdersState({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
          width: 2,
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 64,
            color: isDark ? Colors.grey[700] : Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            "No orders yet",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.grey[500] : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Tap the button below to create your first order",
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.grey[600] : Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final String orderData;
  final int index;
  final bool isDark;
  final bool isPending;

  const _OrderCard({
    required this.orderData,
    required this.index,
    required this.isDark,
    required this.isPending,
  });

  // Parse order data
  Map<String, String> _parseOrderData() {
    final parts = orderData.split('|');
    String name = '';
    String quantity = '1';

    for (var part in parts) {
      if (part.startsWith('QTY:')) {
        quantity = part.substring(4);
      } else if (part != 'SOLD' && part.isNotEmpty) {
        name = part;
      }
    }

    return {'name': name, 'quantity': quantity};
  }

  void _showEditDialog(BuildContext context) {
    final provider = Provider.of<AppProvider>(context, listen: false);
    final orderInfo = _parseOrderData();

    final nameController = TextEditingController(text: orderInfo['name']);
    int editQuantity = int.tryParse(orderInfo['quantity'] ?? '1') ?? 1;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            "Edit Order",
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Order Name",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.grey[400] : Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: nameController,
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  decoration: InputDecoration(
                    hintText: "Order name",
                    hintStyle: TextStyle(
                      color: isDark ? Colors.grey[600] : Colors.grey[400],
                    ),
                    filled: true,
                    fillColor: isDark
                        ? const Color(0xFF0D0D0D)
                        : const Color(0xFFF5F5F5),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "Quantity",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.grey[400] : Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF0D0D0D)
                        : const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Cups",
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            color: const Color(0xFF00704A),
                            onPressed: () {
                              if (editQuantity > 1) {
                                setState(() => editQuantity--);
                              }
                            },
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF00704A).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              "$editQuantity",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF00704A),
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            color: const Color(0xFF00704A),
                            onPressed: () {
                              setState(() => editQuantity++);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00704A),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  String updatedOrder =
                      '${nameController.text}|QTY:$editQuantity';
                  if (!isPending) {
                    updatedOrder += '|SOLD|';
                  }
                  provider.favoriteDrinks[index] = updatedOrder;
                  provider.notifyListeners();
                  Navigator.pop(context);
                }
              },
              child: const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    final provider = Provider.of<AppProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Delete Order",
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
        ),
        content: Text(
          "Are you sure you want to delete this order?",
          style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              provider.removeDrink(index);
              Navigator.pop(context);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  void _toggleSoldStatus(BuildContext context) {
    final provider = Provider.of<AppProvider>(context, listen: false);
    final orderInfo = _parseOrderData();

    if (isPending) {
      // Mark as sold
      provider.favoriteDrinks[index] =
          '${orderInfo['name']}|QTY:${orderInfo['quantity']}|SOLD|';
    } else {
      // Mark as pending
      provider.favoriteDrinks[index] =
          '${orderInfo['name']}|QTY:${orderInfo['quantity']}';
    }
    provider.notifyListeners();
  }

  @override
  Widget build(BuildContext context) {
    final orderInfo = _parseOrderData();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPending
              ? Colors.orange.withOpacity(0.3)
              : Colors.green.withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.3)
                : Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isPending
                  ? [Colors.orange, Colors.deepOrange]
                  : [const Color(0xFF00704A), const Color(0xFF00A86B)],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            isPending ? Icons.pending_actions : Icons.check_circle,
            color: Colors.white,
            size: 24,
          ),
        ),
        title: Text(
          orderInfo['name'] ?? 'Unknown',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        subtitle: Row(
          children: [
            Icon(
              Icons.coffee,
              size: 14,
              color: isDark ? Colors.grey[500] : Colors.grey[600],
            ),
            const SizedBox(width: 4),
            Text(
              "${orderInfo['quantity']} cups",
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.grey[500] : Colors.grey[600],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isPending
                    ? Colors.orange.withOpacity(0.2)
                    : Colors.green.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                isPending ? "Pending" : "Sold",
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: isPending ? Colors.orange : Colors.green,
                ),
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Sold/Pending Toggle Button
            IconButton(
              icon: Icon(
                isPending ? Icons.done_outline : Icons.replay,
                color: isPending ? Colors.green : Colors.orange,
              ),
              onPressed: () => _toggleSoldStatus(context),
              tooltip: isPending ? "Mark as Sold" : "Mark as Pending",
            ),
            // Edit Button
            IconButton(
              icon: Icon(
                Icons.edit_outlined,
                color: isDark
                    ? const Color(0xFF00A86B)
                    : const Color(0xFF00704A),
              ),
              onPressed: () => _showEditDialog(context),
            ),
            // Delete Button
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _showDeleteDialog(context),
            ),
          ],
        ),
      ),
    );
  }
}

// Add Order Form
class AddOrderForm extends StatefulWidget {
  final VoidCallback onClose;

  const AddOrderForm({super.key, required this.onClose});

  @override
  State<AddOrderForm> createState() => _AddOrderFormState();
}

class _AddOrderFormState extends State<AddOrderForm> {
  final _formKey = GlobalKey<FormState>();
  final _orderController = TextEditingController();
  int _coffeeQuantity = 1;

  @override
  void dispose() {
    _orderController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<AppProvider>(context, listen: false);

      // Add order with quantity
      if (_orderController.text.isNotEmpty) {
        String orderData = '${_orderController.text}|QTY:$_coffeeQuantity';
        provider.addDrink(orderData);
      }

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Order added successfully!"),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );

      // Clear form
      _orderController.clear();
      setState(() => _coffeeQuantity = 1);

      // Close form
      widget.onClose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDark = provider.isDarkMode;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle Bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[700] : Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Title
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF00704A), Color(0xFF00A86B)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.add_shopping_cart,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    "New Order",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF0D0D0D),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Order Name
              Text(
                "Order Name *",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.grey[400] : Colors.grey[700],
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _orderController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter order name';
                  }
                  return null;
                },
                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                decoration: InputDecoration(
                  hintText: "e.g., Caramel Macchiato",
                  hintStyle: TextStyle(
                    color: isDark ? Colors.grey[600] : Colors.grey[400],
                  ),
                  filled: true,
                  fillColor: isDark
                      ? const Color(0xFF0D0D0D)
                      : const Color(0xFFF5F5F5),
                  prefixIcon: Icon(
                    Icons.coffee_outlined,
                    color: isDark ? Colors.grey[500] : Colors.grey[600],
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(
                      color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
                      width: 1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(
                      color: Color(0xFF00A86B),
                      width: 2,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Colors.red, width: 1),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Coffee Quantity
              Text(
                "Coffee Quantity",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.grey[400] : Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF0D0D0D)
                      : const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Cups to order",
                      style: TextStyle(
                        fontSize: 16,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    Row(
                      children: [
                        _buildQuantityButton(
                          icon: Icons.remove,
                          onPressed: () {
                            if (_coffeeQuantity > 1) {
                              setState(() => _coffeeQuantity--);
                            }
                          },
                          isDark: isDark,
                        ),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00704A).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            "$_coffeeQuantity",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? const Color(0xFF00A86B)
                                  : const Color(0xFF00704A),
                            ),
                          ),
                        ),
                        _buildQuantityButton(
                          icon: Icons.add,
                          onPressed: () {
                            setState(() => _coffeeQuantity++);
                          },
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00704A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 0,
                  ),
                  onPressed: _submitForm,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_outline),
                      SizedBox(width: 8),
                      Text(
                        "Add Order",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuantityButton({
    required IconData icon,
    required VoidCallback onPressed,
    required bool isDark,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00704A), Color(0xFF00A86B)],
        ),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00704A).withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }
}

// Settings Bottom Sheet
class SettingsBottomSheet extends StatelessWidget {
  const SettingsBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDark = provider.isDarkMode;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle Bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[700] : Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[800] : Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.settings,
                    color: isDark ? Colors.white : Colors.black87,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  "Settings",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF0D0D0D),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Theme Toggle
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0D0D0D) : const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.amber.withOpacity(0.2)
                        : Colors.indigo.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isDark ? Icons.dark_mode : Icons.light_mode,
                    color: isDark ? Colors.amber : Colors.indigo,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Dark Mode",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? Colors.white
                              : const Color(0xFF0D0D0D),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isDark ? "Dark theme enabled" : "Light theme enabled",
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? Colors.grey[500] : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Transform.scale(
                  scale: 1.1,
                  child: Switch(
                    activeColor: const Color(0xFF00A86B),
                    activeTrackColor: const Color(0xFF00704A).withOpacity(0.5),
                    inactiveThumbColor: Colors.grey[400],
                    inactiveTrackColor: Colors.grey[300],
                    value: provider.isDarkMode,
                    onChanged: (_) => provider.toggleTheme(),
                  ),
                ),
              ],
            ),
          ),

          // Reset Button
          Container(
            margin: const EdgeInsets.all(20),
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: const BorderSide(color: Colors.red, width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: isDark
                        ? const Color(0xFF1A1A1A)
                        : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    title: Text(
                      "Reset All Data",
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    content: Text(
                      "Are you sure you want to reset all data? This action cannot be undone.",
                      style: TextStyle(
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Cancel"),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          provider.setUserName("");
                          // Reset stock to 0
                          while (provider.coffeeCount > 0) {
                            provider.decrementCoffee();
                          }
                          provider.favoriteDrinks.clear();
                          provider.notifyListeners();
                          Navigator.pop(context);
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text("All data has been reset"),
                              backgroundColor: Colors.orange,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          );
                        },
                        child: const Text("Reset"),
                      ),
                    ],
                  ),
                );
              },
              icon: const Icon(Icons.refresh, color: Colors.red),
              label: const Text(
                "Reset All Data",
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}








// old claude 

// import 'dart:math';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:starbucks/provider/starbucks_provider.dart';

// class FeatureScreen extends StatefulWidget {
//   const FeatureScreen({super.key});

//   @override
//   State<FeatureScreen> createState() => _FeatureScreenState();
// }

// class _FeatureScreenState extends State<FeatureScreen>
//     with TickerProviderStateMixin {
//   late AnimationController _fabController;
//   late Animation<double> _fabAnimation;
//   bool _isFormOpen = false;

//   @override
//   void initState() {
//     super.initState();
//     _fabController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 300),
//     );
//     _fabAnimation = CurvedAnimation(
//       parent: _fabController,
//       curve: Curves.easeInOut,
//     );
//   }

//   @override
//   void dispose() {
//     _fabController.dispose();
//     super.dispose();
//   }

//   void _toggleForm() {
//     setState(() {
//       _isFormOpen = !_isFormOpen;
//       if (_isFormOpen) {
//         _fabController.forward();
//       } else {
//         _fabController.reverse();
//       }
//     });
//   }

//   void _showSettings(BuildContext context) {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       isScrollControlled: true,
//       builder: (context) => const SettingsBottomSheet(),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<AppProvider>(context);
//     final isDark = provider.isDarkMode;

//     return Scaffold(
//       backgroundColor: isDark
//           ? const Color(0xFF0D0D0D)
//           : const Color(0xFFF8F9FA),
//       appBar: AppBar(
//         elevation: 0,
//         backgroundColor: isDark
//             ? const Color(0xFF1A1A1A)
//             : const Color(0xFF00704A),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.2),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: const Icon(
//                 Icons.storefront,
//                 color: Colors.white,
//                 size: 22,
//               ),
//             ),
//             const SizedBox(width: 12),
//             const Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   "Starbucks Manager",
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                     letterSpacing: 0.5,
//                   ),
//                 ),
//                 Text(
//                   "Inventory System",
//                   style: TextStyle(
//                     color: Colors.white70,
//                     fontSize: 11,
//                     letterSpacing: 0.3,
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//         centerTitle: true,
//         actions: [
//           Container(
//             margin: const EdgeInsets.only(right: 12),
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.2),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: IconButton(
//               icon: const Icon(Icons.settings_outlined, color: Colors.white),
//               onPressed: () => _showSettings(context),
//             ),
//           ),
//         ],
//       ),
//       body: Stack(
//         children: [
//           // Main Content
//           SingleChildScrollView(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Dashboard Stats
//                 const DashboardStats(),
//                 const SizedBox(height: 20),

//                 // Inventory Management
//                 const InventorySection(),
//                 const SizedBox(height: 20),

//                 // Orders List
//                 const OrdersListSection(),
//                 const SizedBox(height: 100),
//               ],
//             ),
//           ),

//           // Floating Form
//           if (_isFormOpen)
//             GestureDetector(
//               onTap: _toggleForm,
//               child: Container(color: Colors.black.withOpacity(0.5)),
//             ),
//           if (_isFormOpen)
//             Positioned(
//               bottom: 0,
//               left: 0,
//               right: 0,
//               child: SlideTransition(
//                 position: Tween<Offset>(
//                   begin: const Offset(0, 1),
//                   end: Offset.zero,
//                 ).animate(_fabAnimation),
//                 child: AddOrderForm(onClose: _toggleForm),
//               ),
//             ),
//         ],
//       ),
//       floatingActionButton: ScaleTransition(
//         scale: Tween<double>(begin: 1.0, end: 0.8).animate(_fabAnimation),
//         child: FloatingActionButton.extended(
//           onPressed: _toggleForm,
//           backgroundColor: isDark
//               ? const Color(0xFF00A86B)
//               : const Color(0xFF00704A),
//           icon: AnimatedRotation(
//             turns: _isFormOpen ? 0.125 : 0,
//             duration: const Duration(milliseconds: 300),
//             child: Icon(_isFormOpen ? Icons.close : Icons.add),
//           ),
//           label: Text(_isFormOpen ? 'Close' : 'New Order'),
//         ),
//       ),
//     );
//   }
// }

// // Dashboard Stats Widget
// class DashboardStats extends StatelessWidget {
//   const DashboardStats({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<AppProvider>(context);
//     final isDark = provider.isDarkMode;

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           "Dashboard Overview",
//           style: TextStyle(
//             fontSize: 22,
//             fontWeight: FontWeight.bold,
//             color: isDark ? Colors.white : const Color(0xFF0D0D0D),
//           ),
//         ),
//         const SizedBox(height: 16),
//         Row(
//           children: [
//             Expanded(
//               child: _StatCard(
//                 icon: Icons.person_outline,
//                 title: "Barista",
//                 value: provider.userName.isEmpty ? "Guest" : provider.userName,
//                 color: Colors.blue,
//                 isDark: isDark,
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: _StatCard(
//                 icon: Icons.coffee,
//                 title: "Total Orders",
//                 value: "${provider.coffeeCount}",
//                 color: Colors.orange,
//                 isDark: isDark,
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }
// }

// class _StatCard extends StatelessWidget {
//   final IconData icon;
//   final String title;
//   final String value;
//   final Color color;
//   final bool isDark;

//   const _StatCard({
//     required this.icon,
//     required this.title,
//     required this.value,
//     required this.color,
//     required this.isDark,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: isDark
//               ? [const Color(0xFF1A1A1A), const Color(0xFF2A2A2A)]
//               : [Colors.white, const Color(0xFFFAFAFA)],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: isDark
//                 ? Colors.black.withOpacity(0.3)
//                 : Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             padding: const EdgeInsets.all(10),
//             decoration: BoxDecoration(
//               color: color.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Icon(icon, color: color, size: 24),
//           ),
//           const SizedBox(height: 12),
//           Text(
//             title,
//             style: TextStyle(
//               fontSize: 12,
//               color: isDark ? Colors.grey[500] : Colors.grey[600],
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//               color: isDark ? Colors.white : const Color(0xFF0D0D0D),
//             ),
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//         ],
//       ),
//     );
//   }
// }

// // Inventory Section
// class InventorySection extends StatelessWidget {
//   const InventorySection({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<AppProvider>(context);
//     final isDark = provider.isDarkMode;

//     // Calculate inventory (example: stock = 100 - orders made)
//     final totalStock = 100;
//     final remaining = max(0, totalStock - provider.coffeeCount);

//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: isDark
//               ? [const Color(0xFF1A1A1A), const Color(0xFF2A2A2A)]
//               : [const Color(0xFF00704A), const Color(0xFF00A86B)],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: isDark
//                 ? Colors.black.withOpacity(0.3)
//                 : const Color(0xFF00704A).withOpacity(0.3),
//             blurRadius: 15,
//             offset: const Offset(0, 5),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               const Text(
//                 "Coffee Inventory",
//                 style: TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//               ),
//               Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 12,
//                   vertical: 6,
//                 ),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.2),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Text(
//                   remaining < 20 ? "Low Stock" : "In Stock",
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 20),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               _InventoryStat(
//                 icon: Icons.inventory_2_outlined,
//                 label: "Total Stock",
//                 value: "$totalStock",
//               ),
//               _InventoryStat(
//                 icon: Icons.shopping_bag_outlined,
//                 label: "Sold",
//                 value: "${provider.coffeeCount}",
//               ),
//               _InventoryStat(
//                 icon: Icons.coffee_outlined,
//                 label: "Remaining",
//                 value: "$remaining",
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           ClipRRect(
//             borderRadius: BorderRadius.circular(10),
//             child: LinearProgressIndicator(
//               value: remaining / totalStock,
//               minHeight: 8,
//               backgroundColor: Colors.white.withOpacity(0.3),
//               valueColor: AlwaysStoppedAnimation<Color>(
//                 remaining < 20 ? Colors.red : Colors.white,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _InventoryStat extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final String value;

//   const _InventoryStat({
//     required this.icon,
//     required this.label,
//     required this.value,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         Icon(icon, color: Colors.white70, size: 28),
//         const SizedBox(height: 8),
//         Text(
//           value,
//           style: const TextStyle(
//             fontSize: 24,
//             fontWeight: FontWeight.bold,
//             color: Colors.white,
//           ),
//         ),
//         Text(
//           label,
//           style: const TextStyle(fontSize: 12, color: Colors.white70),
//         ),
//       ],
//     );
//   }
// }

// // Orders List Section
// class OrdersListSection extends StatelessWidget {
//   const OrdersListSection({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<AppProvider>(context);
//     final isDark = provider.isDarkMode;

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(
//               "Recent Orders",
//               style: TextStyle(
//                 fontSize: 22,
//                 fontWeight: FontWeight.bold,
//                 color: isDark ? Colors.white : const Color(0xFF0D0D0D),
//               ),
//             ),
//             TextButton.icon(
//               onPressed: () {},
//               icon: const Icon(Icons.filter_list, size: 18),
//               label: const Text("Filter"),
//             ),
//           ],
//         ),
//         const SizedBox(height: 12),
//         provider.favoriteDrinks.isEmpty
//             ? _EmptyOrdersState(isDark: isDark)
//             : ListView.builder(
//                 shrinkWrap: true,
//                 physics: const NeverScrollableScrollPhysics(),
//                 itemCount: provider.favoriteDrinks.length,
//                 itemBuilder: (context, index) {
//                   return _OrderCard(
//                     orderName: provider.favoriteDrinks[index],
//                     index: index,
//                     isDark: isDark,
//                   );
//                 },
//               ),
//       ],
//     );
//   }
// }

// class _EmptyOrdersState extends StatelessWidget {
//   final bool isDark;

//   const _EmptyOrdersState({required this.isDark});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(40),
//       decoration: BoxDecoration(
//         color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(
//           color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
//           width: 2,
//           style: BorderStyle.solid,
//         ),
//       ),
//       child: Column(
//         children: [
//           Icon(
//             Icons.receipt_long_outlined,
//             size: 64,
//             color: isDark ? Colors.grey[700] : Colors.grey[400],
//           ),
//           const SizedBox(height: 16),
//           Text(
//             "No orders yet",
//             style: TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.w600,
//               color: isDark ? Colors.grey[500] : Colors.grey[600],
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             "Tap the button below to create your first order",
//             style: TextStyle(
//               fontSize: 14,
//               color: isDark ? Colors.grey[600] : Colors.grey[500],
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _OrderCard extends StatelessWidget {
//   final String orderName;
//   final int index;
//   final bool isDark;

//   const _OrderCard({
//     required this.orderName,
//     required this.index,
//     required this.isDark,
//   });

//   void _showEditDialog(BuildContext context) {
//     final provider = Provider.of<AppProvider>(context, listen: false);
//     final controller = TextEditingController(text: orderName);

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         title: Text(
//           "Edit Order",
//           style: TextStyle(color: isDark ? Colors.white : Colors.black87),
//         ),
//         content: TextField(
//           controller: controller,
//           style: TextStyle(color: isDark ? Colors.white : Colors.black87),
//           decoration: InputDecoration(
//             hintText: "Order name",
//             hintStyle: TextStyle(
//               color: isDark ? Colors.grey[600] : Colors.grey[400],
//             ),
//             filled: true,
//             fillColor: isDark
//                 ? const Color(0xFF0D0D0D)
//                 : const Color(0xFFF5F5F5),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("Cancel"),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF00704A),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//             onPressed: () {
//               if (controller.text.isNotEmpty) {
//                 provider.favoriteDrinks[index] = controller.text;
//                 provider.notifyListeners();
//                 Navigator.pop(context);
//               }
//             },
//             child: const Text("Save"),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showDeleteDialog(BuildContext context) {
//     final provider = Provider.of<AppProvider>(context, listen: false);

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         title: Text(
//           "Delete Order",
//           style: TextStyle(color: isDark ? Colors.white : Colors.black87),
//         ),
//         content: Text(
//           "Are you sure you want to delete this order?",
//           style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600]),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("Cancel"),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//             onPressed: () {
//               provider.removeDrink(index);
//               Navigator.pop(context);
//             },
//             child: const Text("Delete"),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       decoration: BoxDecoration(
//         color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: isDark
//                 ? Colors.black.withOpacity(0.3)
//                 : Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: ListTile(
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 16,
//           vertical: 12,
//         ),
//         leading: Container(
//           padding: const EdgeInsets.all(10),
//           decoration: BoxDecoration(
//             gradient: const LinearGradient(
//               colors: [Color(0xFF00704A), Color(0xFF00A86B)],
//             ),
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: const Icon(Icons.coffee, color: Colors.white, size: 24),
//         ),
//         title: Text(
//           orderName,
//           style: TextStyle(
//             fontWeight: FontWeight.w600,
//             fontSize: 16,
//             color: isDark ? Colors.white : Colors.black87,
//           ),
//         ),
//         subtitle: Text(
//           "Order #${index + 1001}",
//           style: TextStyle(
//             fontSize: 12,
//             color: isDark ? Colors.grey[500] : Colors.grey[600],
//           ),
//         ),
//         trailing: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             IconButton(
//               icon: Icon(
//                 Icons.edit_outlined,
//                 color: isDark
//                     ? const Color(0xFF00A86B)
//                     : const Color(0xFF00704A),
//               ),
//               onPressed: () => _showEditDialog(context),
//             ),
//             IconButton(
//               icon: const Icon(Icons.delete_outline, color: Colors.red),
//               onPressed: () => _showDeleteDialog(context),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // Add Order Form
// class AddOrderForm extends StatefulWidget {
//   final VoidCallback onClose;

//   const AddOrderForm({super.key, required this.onClose});

//   @override
//   State<AddOrderForm> createState() => _AddOrderFormState();
// }

// class _AddOrderFormState extends State<AddOrderForm> {
//   final _formKey = GlobalKey<FormState>();
//   final _nameController = TextEditingController();
//   final _orderController = TextEditingController();
//   int _coffeeQuantity = 1;

//   @override
//   void dispose() {
//     _nameController.dispose();
//     _orderController.dispose();
//     super.dispose();
//   }

//   void _submitForm() {
//     if (_formKey.currentState!.validate()) {
//       final provider = Provider.of<AppProvider>(context, listen: false);

//       // Save name if provided
//       if (_nameController.text.isNotEmpty) {
//         provider.setUserName(_nameController.text);
//       }

//       // Add order
//       if (_orderController.text.isNotEmpty) {
//         provider.addDrink(_orderController.text);
//       }

//       // Add coffee count
//       for (int i = 0; i < _coffeeQuantity; i++) {
//         provider.incrementCoffee();
//       }

//       // Show success message
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: const Text("Order added successfully!"),
//           backgroundColor: Colors.green,
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//         ),
//       );

//       // Clear form
//       _nameController.clear();
//       _orderController.clear();
//       setState(() => _coffeeQuantity = 1);

//       // Close form
//       widget.onClose();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<AppProvider>(context);
//     final isDark = provider.isDarkMode;

//     return Container(
//       decoration: BoxDecoration(
//         color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
//         borderRadius: const BorderRadius.only(
//           topLeft: Radius.circular(30),
//           topRight: Radius.circular(30),
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.3),
//             blurRadius: 20,
//             offset: const Offset(0, -5),
//           ),
//         ],
//       ),
//       child: SingleChildScrollView(
//         padding: EdgeInsets.only(
//           left: 20,
//           right: 20,
//           top: 20,
//           bottom: MediaQuery.of(context).viewInsets.bottom + 20,
//         ),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               // Handle Bar
//               Center(
//                 child: Container(
//                   width: 40,
//                   height: 4,
//                   decoration: BoxDecoration(
//                     color: isDark ? Colors.grey[700] : Colors.grey[300],
//                     borderRadius: BorderRadius.circular(2),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 20),

//               // Title
//               Row(
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.all(10),
//                     decoration: BoxDecoration(
//                       gradient: const LinearGradient(
//                         colors: [Color(0xFF00704A), Color(0xFF00A86B)],
//                       ),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: const Icon(
//                       Icons.add_shopping_cart,
//                       color: Colors.white,
//                       size: 24,
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Text(
//                     "New Order",
//                     style: TextStyle(
//                       fontSize: 24,
//                       fontWeight: FontWeight.bold,
//                       color: isDark ? Colors.white : const Color(0xFF0D0D0D),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 24),

//               // Barista Name
//               Text(
//                 "Barista Name",
//                 style: TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                   color: isDark ? Colors.grey[400] : Colors.grey[700],
//                 ),
//               ),
//               const SizedBox(height: 8),
//               TextFormField(
//                 controller: _nameController,
//                 style: TextStyle(color: isDark ? Colors.white : Colors.black87),
//                 decoration: InputDecoration(
//                   hintText: provider.userName.isEmpty
//                       ? "Enter your name"
//                       : provider.userName,
//                   hintStyle: TextStyle(
//                     color: isDark ? Colors.grey[600] : Colors.grey[400],
//                   ),
//                   filled: true,
//                   fillColor: isDark
//                       ? const Color(0xFF0D0D0D)
//                       : const Color(0xFFF5F5F5),
//                   prefixIcon: Icon(
//                     Icons.person_outline,
//                     color: isDark ? Colors.grey[500] : Colors.grey[600],
//                   ),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(15),
//                     borderSide: BorderSide.none,
//                   ),
//                   enabledBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(15),
//                     borderSide: BorderSide(
//                       color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
//                       width: 1,
//                     ),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(15),
//                     borderSide: const BorderSide(
//                       color: Color(0xFF00A86B),
//                       width: 2,
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 20),

//               // Order Name
//               Text(
//                 "Order Name *",
//                 style: TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                   color: isDark ? Colors.grey[400] : Colors.grey[700],
//                 ),
//               ),
//               const SizedBox(height: 8),
//               TextFormField(
//                 controller: _orderController,
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Please enter order name';
//                   }
//                   return null;
//                 },
//                 style: TextStyle(color: isDark ? Colors.white : Colors.black87),
//                 decoration: InputDecoration(
//                   hintText: "e.g., Caramel Macchiato",
//                   hintStyle: TextStyle(
//                     color: isDark ? Colors.grey[600] : Colors.grey[400],
//                   ),
//                   filled: true,
//                   fillColor: isDark
//                       ? const Color(0xFF0D0D0D)
//                       : const Color(0xFFF5F5F5),
//                   prefixIcon: Icon(
//                     Icons.coffee_outlined,
//                     color: isDark ? Colors.grey[500] : Colors.grey[600],
//                   ),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(15),
//                     borderSide: BorderSide.none,
//                   ),
//                   enabledBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(15),
//                     borderSide: BorderSide(
//                       color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
//                       width: 1,
//                     ),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(15),
//                     borderSide: const BorderSide(
//                       color: Color(0xFF00A86B),
//                       width: 2,
//                     ),
//                   ),
//                   errorBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(15),
//                     borderSide: const BorderSide(color: Colors.red, width: 1),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 20),

//               // Coffee Quantity
//               Text(
//                 "Coffee Quantity",
//                 style: TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                   color: isDark ? Colors.grey[400] : Colors.grey[700],
//                 ),
//               ),
//               const SizedBox(height: 12),
//               Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   color: isDark
//                       ? const Color(0xFF0D0D0D)
//                       : const Color(0xFFF5F5F5),
//                   borderRadius: BorderRadius.circular(15),
//                   border: Border.all(
//                     color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
//                     width: 1,
//                   ),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       "Cups to add",
//                       style: TextStyle(
//                         fontSize: 16,
//                         color: isDark ? Colors.white : Colors.black87,
//                       ),
//                     ),
//                     Row(
//                       children: [
//                         _buildQuantityButton(
//                           icon: Icons.remove,
//                           onPressed: () {
//                             if (_coffeeQuantity > 1) {
//                               setState(() => _coffeeQuantity--);
//                             }
//                           },
//                           isDark: isDark,
//                         ),
//                         Container(
//                           margin: const EdgeInsets.symmetric(horizontal: 16),
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 20,
//                             vertical: 8,
//                           ),
//                           decoration: BoxDecoration(
//                             color: const Color(0xFF00704A).withOpacity(0.1),
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                           child: Text(
//                             "$_coffeeQuantity",
//                             style: TextStyle(
//                               fontSize: 20,
//                               fontWeight: FontWeight.bold,
//                               color: isDark
//                                   ? const Color(0xFF00A86B)
//                                   : const Color(0xFF00704A),
//                             ),
//                           ),
//                         ),
//                         _buildQuantityButton(
//                           icon: Icons.add,
//                           onPressed: () {
//                             setState(() => _coffeeQuantity++);
//                           },
//                           isDark: isDark,
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 24),

//               // Submit Button
//               SizedBox(
//                 width: double.infinity,
//                 height: 56,
//                 child: ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF00704A),
//                     foregroundColor: Colors.white,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(15),
//                     ),
//                     elevation: 0,
//                   ),
//                   onPressed: _submitForm,
//                   child: const Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(Icons.check_circle_outline),
//                       SizedBox(width: 8),
//                       Text(
//                         "Add Order",
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                           letterSpacing: 0.5,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildQuantityButton({
//     required IconData icon,
//     required VoidCallback onPressed,
//     required bool isDark,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         gradient: const LinearGradient(
//           colors: [Color(0xFF00704A), Color(0xFF00A86B)],
//         ),
//         borderRadius: BorderRadius.circular(10),
//         boxShadow: [
//           BoxShadow(
//             color: const Color(0xFF00704A).withOpacity(0.3),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           onTap: onPressed,
//           borderRadius: BorderRadius.circular(10),
//           child: Padding(
//             padding: const EdgeInsets.all(10),
//             child: Icon(icon, color: Colors.white, size: 20),
//           ),
//         ),
//       ),
//     );
//   }
// }

// // Settings Bottom Sheet
// class SettingsBottomSheet extends StatelessWidget {
//   const SettingsBottomSheet({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<AppProvider>(context);
//     final isDark = provider.isDarkMode;

//     return Container(
//       decoration: BoxDecoration(
//         color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
//         borderRadius: const BorderRadius.only(
//           topLeft: Radius.circular(30),
//           topRight: Radius.circular(30),
//         ),
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           // Handle Bar
//           Container(
//             margin: const EdgeInsets.only(top: 12),
//             width: 40,
//             height: 4,
//             decoration: BoxDecoration(
//               color: isDark ? Colors.grey[700] : Colors.grey[300],
//               borderRadius: BorderRadius.circular(2),
//             ),
//           ),
//           const SizedBox(height: 20),

//           // Title
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 20),
//             child: Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(10),
//                   decoration: BoxDecoration(
//                     color: isDark ? Colors.grey[800] : Colors.grey[200],
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Icon(
//                     Icons.settings,
//                     color: isDark ? Colors.white : Colors.black87,
//                     size: 24,
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Text(
//                   "Settings",
//                   style: TextStyle(
//                     fontSize: 24,
//                     fontWeight: FontWeight.bold,
//                     color: isDark ? Colors.white : const Color(0xFF0D0D0D),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 24),

//           // Theme Toggle
//           Container(
//             margin: const EdgeInsets.symmetric(horizontal: 20),
//             padding: const EdgeInsets.all(20),
//             decoration: BoxDecoration(
//               color: isDark ? const Color(0xFF0D0D0D) : const Color(0xFFF5F5F5),
//               borderRadius: BorderRadius.circular(16),
//               border: Border.all(
//                 color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
//                 width: 1,
//               ),
//             ),
//             child: Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: isDark
//                         ? Colors.amber.withOpacity(0.2)
//                         : Colors.indigo.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Icon(
//                     isDark ? Icons.dark_mode : Icons.light_mode,
//                     color: isDark ? Colors.amber : Colors.indigo,
//                     size: 28,
//                   ),
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         "Dark Mode",
//                         style: TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                           color: isDark
//                               ? Colors.white
//                               : const Color(0xFF0D0D0D),
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         isDark ? "Dark theme enabled" : "Light theme enabled",
//                         style: TextStyle(
//                           fontSize: 13,
//                           color: isDark ? Colors.grey[500] : Colors.grey[600],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Transform.scale(
//                   scale: 1.1,
//                   child: Switch(
//                     activeColor: const Color(0xFF00A86B),
//                     activeTrackColor: const Color(0xFF00704A).withOpacity(0.5),
//                     inactiveThumbColor: Colors.grey[400],
//                     inactiveTrackColor: Colors.grey[300],
//                     value: provider.isDarkMode,
//                     onChanged: (_) => provider.toggleTheme(),
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Reset Button
//           Container(
//             margin: const EdgeInsets.all(20),
//             width: double.infinity,
//             child: OutlinedButton.icon(
//               style: OutlinedButton.styleFrom(
//                 padding: const EdgeInsets.symmetric(vertical: 16),
//                 side: const BorderSide(color: Colors.red, width: 2),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(15),
//                 ),
//               ),
//               onPressed: () {
//                 showDialog(
//                   context: context,
//                   builder: (context) => AlertDialog(
//                     backgroundColor: isDark
//                         ? const Color(0xFF1A1A1A)
//                         : Colors.white,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     title: Text(
//                       "Reset All Data",
//                       style: TextStyle(
//                         color: isDark ? Colors.white : Colors.black87,
//                       ),
//                     ),
//                     content: Text(
//                       "Are you sure you want to reset all data? This action cannot be undone.",
//                       style: TextStyle(
//                         color: isDark ? Colors.grey[400] : Colors.grey[600],
//                       ),
//                     ),
//                     actions: [
//                       TextButton(
//                         onPressed: () => Navigator.pop(context),
//                         child: const Text("Cancel"),
//                       ),
//                       ElevatedButton(
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.red,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                         ),
//                         onPressed: () {
//                           provider.setUserName("");
//                           while (provider.coffeeCount > 0) {
//                             provider.decrementCoffee();
//                           }
//                           provider.favoriteDrinks.clear();
//                           provider.notifyListeners();
//                           Navigator.pop(context);
//                           Navigator.pop(context);
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             SnackBar(
//                               content: const Text("All data has been reset"),
//                               backgroundColor: Colors.orange,
//                               behavior: SnackBarBehavior.floating,
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(10),
//                               ),
//                             ),
//                           );
//                         },
//                         child: const Text("Reset"),
//                       ),
//                     ],
//                   ),
//                 );
//               },
//               icon: const Icon(Icons.refresh, color: Colors.red),
//               label: const Text(
//                 "Reset All Data",
//                 style: TextStyle(
//                   color: Colors.red,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//           ),

//           SizedBox(height: MediaQuery.of(context).padding.bottom),
//         ],
//       ),
//     );
//   }
// }
