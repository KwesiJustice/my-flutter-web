import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:pos/provider/user_provider.dart';

class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Removed unused variable userProvider
    return Scaffold(
      appBar: AppBar(title: const Text('Customer Dashboard')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('Welcome, Customer!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            icon: const Icon(Icons.list),
            label: const Text('Product List'),
            onPressed: () => Navigator.pushNamed(context, '/product_list'),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            icon: const Icon(Icons.shopping_cart),
            label: const Text('Cart/Checkout'),
            onPressed: () => Navigator.pushNamed(context, '/cart'),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            icon: const Icon(Icons.receipt),
            label: const Text('Receipts'),
            onPressed: () => Navigator.pushNamed(context, '/receipt'),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            icon: const Icon(Icons.bar_chart),
            label: const Text('My Stats'),
            onPressed: () => Navigator.pushNamed(context, '/user_stats'),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            icon: const Icon(Icons.person),
            label: const Text('My Profile'),
            onPressed: () => Navigator.pushNamed(context, '/customer_profile'),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            icon: const Icon(Icons.history),
            label: const Text('Purchase History'),
            onPressed: () => Navigator.pushNamed(context, '/purchase_history'),
          ),
        ],
      ),
    );
  }
}
