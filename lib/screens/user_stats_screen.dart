import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pos/services/user_stats_service.dart';
import 'package:pos/models/user_stats_model.dart';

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
      final stats = await UserStatsService().fetchUserStats(user.uid);
      setState(() { _stats = stats; _loading = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Stats'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'logout') {
                await FirebaseAuth.instance.signOut();
                if (context.mounted) {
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
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Error: $_error'))
              : _stats == null
                  ? const Center(child: Text('No stats found.'))
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Text('Registration Date: ${_stats!.registrationDate}'),
                        Text('Total Purchases: ${_stats!.totalPurchases}'),
                        Text('Total Amount Spent: ${_stats!.totalAmountSpent.toStringAsFixed(2)}'),
                        Text('Average Purchase Value: ${_stats!.averagePurchaseValue.toStringAsFixed(2)}'),
                        Text('Total Items Purchased: ${_stats!.totalItemsPurchased}'),
                        Text('Last Purchase Date: ${_stats!.lastPurchaseDate ?? "-"}'),
                        Text('Visit Frequency: ${_stats!.visitFrequency}'),
                        Text('Loyalty Points: ${_stats!.loyaltyPoints}'),
                        Text('Preferred Payment Method: ${_stats!.preferredPaymentMethod}'),
                        Text('Cart Abandonment Rate: ${(_stats!.cartAbandonmentRate * 100).toStringAsFixed(1)}%'),
                        Text('Avg. Time Between Purchases: ${_stats!.averageTimeBetweenPurchasesDays.toStringAsFixed(2)} days'),
                        const SizedBox(height: 16),
                        Text('Favorite Categories: ${_stats!.favoriteCategories.join(", ")}'),
                        Text('Favorite Brands: ${_stats!.favoriteBrands.join(", ")}'),
                        const SizedBox(height: 16),
                        Text('Most Frequent Products:'),
                        ..._stats!.mostFrequentProducts.map((p) => Text('• ${p.name} (x${p.count})')),
                        const SizedBox(height: 16),
                        Text('Recent Purchases:'),
                        ..._stats!.recentPurchases.map((r) => Text('• ${r.date}: ${r.amount} (${r.items} items)')),
                        const SizedBox(height: 16),
                        Text('Feedback:'),
                        ..._stats!.feedback.map((f) => Text('• ${f.date}: ${f.rating}★ - ${f.comment}')),
                      ],
                    ),
    );
  }
}
