import 'package:flutter/material.dart';
import 'package:pos/models/user_role.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    // Accessibility: Focus traversal, button spacing, and error handling
    void navigate(BuildContext context, String route) {
      try {
        Navigator.pushNamed(context, route);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Navigation error: $e')),
        );
      }
    }

    final List<_AdminAction> actions = [
      const _AdminAction('Inventory Management', Icons.inventory, '/inventory', ['admin']),
      const _AdminAction('Register Product', Icons.add_box, '/registerProduct', ['admin', 'staff']),
      const _AdminAction('User Management', Icons.people, '/user_management', ['admin']),
      const _AdminAction('Cart/Checkout', Icons.shopping_cart, '/cart', ['admin', 'staff']),
      const _AdminAction('Product List', Icons.list, '/product_list', ['admin', 'staff', 'viewer']),
      const _AdminAction('Receipts', Icons.receipt, '/receipt', ['admin', 'staff']),
      const _AdminAction('User Stats', Icons.bar_chart, '/user_stats', ['admin', 'staff', 'viewer']),
    ];

    String selectedRole = 'admin';
    final List<String> roles = ['admin', 'cashier', 'customer'];

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: StatefulBuilder(
        builder: (context, setState) => ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text('Welcome, Admin!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            Row(
              children: [
                const Text('Authority Level: ', style: TextStyle
                (fontWeight: FontWeight.bold)),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: selectedRole,
                  items: roles.map((role) {
                    final userRole = UserRoleExtension.fromString(role);
                    final authority = userRole.authorityLevel;
                    final displayName = role[0].toUpperCase() + role.substring(1);
                    return DropdownMenuItem<String>(
                      value: role,
                      child: Text('$displayName (Authority: $authority)'),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => selectedRole = value);
                  },
                ),
// ...existing code...
              ],
            ),
            const SizedBox(height: 16),
            ...actions.where((action) => action.authorities.contains(selectedRole)).map((action) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: ElevatedButton.icon(
                    icon: Icon(action.icon),
                    label: Text(action.label),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      textStyle: const TextStyle(fontSize: 16),
                    ),
                    onPressed: () => navigate(context, action.route),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class _AdminAction {
  const _AdminAction(this.label, this.icon, this.route, this.authorities);
  final String label;
  final IconData icon;
  final String route;
  final List<String> authorities; // e.g. ['admin', 'staff', 'viewer']
}
