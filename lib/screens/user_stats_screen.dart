import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos/features/user_auth/firebase_auth_implementation/firebase_auth_services.dart';
import 'package:pos/models/user_stats_model.dart';
import 'package:pos/provider/user_provider.dart';
import 'package:pos/services/user_stats_service.dart';
import 'package:provider/provider.dart';

import 'user_management_screen.dart';

class UserStatsScreen extends StatefulWidget {
  const UserStatsScreen({super.key});

  @override
  State<UserStatsScreen> createState() => _UserStatsScreenState();
}

class _UserStatsScreenState extends State<UserStatsScreen> {
  UserStats? _stats;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchStats();
  }

  Future<void> _fetchStats() async {
    setState(() { _loading = true; _error = null; });
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('User not logged in');
      final stats = await UserStatsService().fetchOrCreateUserStats(user.uid);
      setState(() { _stats = stats; _loading = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  // Call this after a successful purchase
  Future<void> updateStatsAfterPurchase({
    required double amount,
    required int items,
    required List<String> productIds,
    required String category,
    required String brand,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final stats = await UserStatsService().fetchOrCreateUserStats(user.uid);
    if (stats == null) return;
    final newTotalPurchases = stats.totalPurchases + 1;
    final newTotalAmount = stats.totalAmountSpent + amount;
    final newTotalItems = stats.totalItemsPurchased + items;
    final newAvgPurchaseValue = newTotalAmount / newTotalPurchases;
    final now = DateTime.now();
    final newRecentPurchases = List<RecentPurchase>.from(stats.recentPurchases)
      ..insert(0, RecentPurchase(date: now, amount: amount, items: items, products: productIds));
    if (newRecentPurchases.length > 5) newRecentPurchases.removeLast();
    final newFavoriteCategories = List<String>.from(stats.favoriteCategories);
    if (!newFavoriteCategories.contains(category)) newFavoriteCategories.add(category);
    final newFavoriteBrands = List<String>.from(stats.favoriteBrands);
    if (!newFavoriteBrands.contains(brand)) newFavoriteBrands.add(brand);
    final updatedStats = stats.copyWith(
      totalPurchases: newTotalPurchases,
      totalAmountSpent: newTotalAmount,
      averagePurchaseValue: newAvgPurchaseValue,
      totalItemsPurchased: newTotalItems,
      lastPurchaseDate: now,
      recentPurchases: newRecentPurchases,
      favoriteCategories: newFavoriteCategories,
      favoriteBrands: newFavoriteBrands,
    );
    await UserStatsService().updateUserStats(user.uid, updatedStats);
    await _fetchStats();
  }

  // Call this after user leaves feedback
  Future<void> addUserFeedback({
    required int rating,
    required String comment,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final stats = await UserStatsService().fetchOrCreateUserStats(user.uid);
    if (stats == null) return;
    final now = DateTime.now();
    final newFeedback = List<UserFeedback>.from(stats.feedback)
      ..insert(0, UserFeedback(date: now, rating: rating, comment: comment));
    final updatedStats = stats.copyWith(feedback: newFeedback);
    await UserStatsService().updateUserStats(user.uid, updatedStats);
    await _fetchStats();
  }

  bool _isAdmin(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    return userProvider.isAdmin;
  }

  bool _isCashier(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    return userProvider.isCashier;
  }

  bool _isCustomer(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    return userProvider.isCustomer;
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = _isAdmin(context);
    final isCashier = _isCashier(context);
    final isCustomer = _isCustomer(context);
    final FirebaseAuthService authService = FirebaseAuthService();
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Stats'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'logout') {
                await authService.signOut(context);
                if (context.mounted) {
                  Provider.of<UserProvider>(context, listen: false).logout();
                  Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                }
              } else if (value == 'stats') {
                // Already on stats screen, maybe show a message or do nothing
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'stats',
                child: Text('User Stats'),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Text('Logout'),
              ),
            ],
          ),
        ],
      ),
      drawer: Drawer(
        child: Consumer<UserProvider>(
          builder: (context, userProvider, _) {
            final isAdmin = userProvider.isAdmin;
            return ListView(
              padding: EdgeInsets.zero,
              children: [
                const DrawerHeader(
                  decoration: BoxDecoration(color: Colors.blue),
                  child: Text('Navigation', style: TextStyle(color: Colors.white, fontSize: 24)),
                ),
                ListTile(
                  leading: const Icon(Icons.home),
                  title: const Text('Home'),
                  onTap: () {
                    Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.shopping_cart),
                  title: const Text('Cart'),
                  onTap: () {
                    Navigator.pushNamed(context, '/cart');
                  },
                ),
                if (isAdmin)
                  ListTile(
                    leading: const Icon(Icons.inventory),
                    title: const Text('Inventory'),
                    onTap: () {
                      Navigator.pushNamed(context, '/inventory');
                    },
                  ),
                if (isAdmin)
                  ListTile(
                    leading: const Icon(Icons.add_box),
                    title: const Text('Register Product'),
                    onTap: () {
                      Navigator.pushNamed(context, '/registerProduct');
                    },
                  ),
                if (isAdmin)
                  ListTile(
                    leading: const Icon(Icons.manage_accounts),
                    title: const Text('User Management'),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const UserManagementScreen()),
                      );
                    },
                  ),
                ListTile(
                  leading: const Icon(Icons.qr_code),
                  title: const Text('QR Codes'),
                  onTap: () {
                    Navigator.pushNamed(context, '/qrDisplay');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.bar_chart),
                  title: const Text('User Stats'),
                  onTap: () {
                    Navigator.pop(context); // Close drawer
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Logout'),
                  onTap: () async {
                    final authService = FirebaseAuthService();
                    await authService.signOut(context);
                    if (context.mounted) {
                      Provider.of<UserProvider>(context, listen: false).logout();
                      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                    }
                  },
                ),
              ],
            );
          },
        ),
      ),
      body: (isAdmin || isCashier || isCustomer)
          ? _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(child: Text('Error: $_error'))
                  : _stats == null
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('No stats found.'),
                            ],
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            if (isAdmin) ...[
                              ExpansionTile(
                                title: const Text('General'),
                                children: [
                                  Text('Registration Date: ${DateFormat.yMMMd().format(_stats!.registrationDate)}'),
                                  Text('Total Purchases: ${_stats!.totalPurchases}'),
                                  Text('Total Amount Spent: ${_stats!.totalAmountSpent.toStringAsFixed(2)}'),
                                  Text('Average Purchase Value: ${_stats!.averagePurchaseValue.toStringAsFixed(2)}'),
                                  Text('Total Items Purchased: ${_stats!.totalItemsPurchased}'),
                                  Text('Last Purchase Date: ${_stats!.lastPurchaseDate != null ? DateFormat.yMMMd().format(_stats!.lastPurchaseDate!) : "-"}'),
                                  Text('Visit Frequency: ${_stats!.visitFrequency}'),
                                  Text('Loyalty Points: ${_stats!.loyaltyPoints}'),
                                  Text('Preferred Payment Method: ${_stats!.preferredPaymentMethod}'),
                                  Text('Cart Abandonment Rate: ${(_stats!.cartAbandonmentRate * 100).toStringAsFixed(1)}%'),
                                  Text('Avg. Time Between Purchases: ${_stats!.averageTimeBetweenPurchasesDays.toStringAsFixed(2)} days'),
                                ],
                              ),
                              ExpansionTile(
                                title: const Text('Favorites'),
                                children: [
                                  Text('Favorite Categories: ${_stats!.favoriteCategories.join(", ")}'),
                                  Text('Favorite Brands: ${_stats!.favoriteBrands.join(", ")}'),
                                ],
                              ),
                              ExpansionTile(
                                title: const Text('Most Frequent Products'),
                                children: _stats!.mostFrequentProducts.isEmpty
                                    ? [const Text('No data')] 
                                    : _stats!.mostFrequentProducts.map((p) => Text('• ${p.name} (x${p.count})')).toList(),
                              ),
                              ExpansionTile(
                                title: const Text('Recent Purchases'),
                                children: _stats!.recentPurchases.isEmpty
                                    ? [const Text('No data')]
                                    : _stats!.recentPurchases.map((r) => Text('• ${DateFormat.yMMMd().format(r.date)}: ${r.amount} (${r.items} items)')).toList(),
                              ),
                              ExpansionTile(
                                title: const Text('Feedback'),
                                children: _stats!.feedback.isEmpty
                                    ? [const Text('No feedback')]
                                    : _stats!.feedback.map((f) => Text('• ${DateFormat.yMMMd().format(f.date)}: ${f.rating}★ - ${f.comment}')).toList(),
                              ),
                            ],
                            if (isCashier) ...[
                              ExpansionTile(
                                title: const Text('Sales Overview'),
                                children: [
                                  Text('Total Sales: ${_stats!.totalPurchases}'),
                                  Text('Total Sales Amount: ${_stats!.totalAmountSpent.toStringAsFixed(2)}'),
                                  Text('Average Sale Value: ${_stats!.averagePurchaseValue.toStringAsFixed(2)}'),
                                  Text('Total Items Sold: ${_stats!.totalItemsPurchased}'),
                                ],
                              ),
                              ExpansionTile(
                                title: const Text('Recent Sales'),
                                children: _stats!.recentPurchases.isEmpty
                                    ? [const Text('No data')]
                                    : _stats!.recentPurchases.map((r) => Text('• ${DateFormat.yMMMd().format(r.date)}: ${r.amount} (${r.items} items)')).toList(),
                              ),
                            ],
                            if (isCustomer) ...[
                              ExpansionTile(
                                title: const Text('My Activity'),
                                children: [
                                  Text('Total Purchases: ${_stats!.totalPurchases}'),
                                  Text('Total Amount Spent: ${_stats!.totalAmountSpent.toStringAsFixed(2)}'),
                                  Text('Loyalty Points: ${_stats!.loyaltyPoints}'),
                                  Text('Last Purchase Date: ${_stats!.lastPurchaseDate != null ? DateFormat.yMMMd().format(_stats!.lastPurchaseDate!) : "-"}'),
                                ],
                              ),
                              ExpansionTile(
                                title: const Text('Recent Purchases'),
                                children: _stats!.recentPurchases.isEmpty
                                    ? [const Text('No data')]
                                    : _stats!.recentPurchases.map((r) => Text('• ${DateFormat.yMMMd().format(r.date)}: ${r.amount} (${r.items} items)')).toList(),
                              ),
                              ExpansionTile(
                                title: const Text('Feedback'),
                                children: _stats!.feedback.isEmpty
                                    ? [const Text('No feedback')]
                                    : _stats!.feedback.map((f) => Text('• ${DateFormat.yMMMd().format(f.date)}: ${f.rating}★ - ${f.comment}')).toList(),
                              ),
                            ],
                          ],
                        )
          : const Center(child: Text('You do not have permission to access this page.')),
    );
  }
}
