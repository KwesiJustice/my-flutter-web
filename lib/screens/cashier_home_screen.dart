import 'package:flutter/material.dart';
// Removed unused imports

class CashierHomeScreen extends StatelessWidget {
  const CashierHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Removed unused variable userProvider
    return Scaffold(
      appBar: AppBar(title: const Text('Cashier Dashboard')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('Welcome, Cashier!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            icon: const Icon(Icons.inventory),
            label: const Text('Inventory (View Only)'),
            onPressed: () => Navigator.pushNamed(context, '/inventory'),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.shopping_cart),
            label: const Text('Cart/Checkout'),
            onPressed: () => Navigator.pushNamed(context, '/cart'),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.list),
            label: const Text('Product List'),
            onPressed: () => Navigator.pushNamed(context, '/product_list'),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.bar_chart),
            label: const Text('User Stats'),
            onPressed: () => Navigator.pushNamed(context, '/user_stats'),
          ),
        ],
      ),
    );
  }
}
