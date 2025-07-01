import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_stats_model.dart';

class UserStatsService {
  final FirebaseFirestore firestore;
  UserStatsService({FirebaseFirestore? firestore}) : firestore = firestore ?? FirebaseFirestore.instance;

  // Fetch user stats from Firestore
  Future<UserStats?> fetchUserStats(String userId) async {
    final doc = await firestore.collection('users').doc(userId).get();
    if (doc.exists && doc.data()?['stats'] != null) {
      return UserStats.fromMap(doc.data()!['stats']);
    }
    return null;
  }

  // Update user stats in Firestore
  Future<void> updateUserStats(String userId, UserStats stats) async {
    await firestore.collection('users').doc(userId).set(
      {'stats': stats.toMap()},
      SetOptions(merge: true),
    );
  }

  // Call this after a successful purchase
  Future<void> updateStatsAfterPurchase({
    required String userId,
    required double amount,
    required int items,
    required List<String> productIds,
    required String category,
    required String brand,
  }) async {
    final stats = await fetchUserStats(userId);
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
    await updateUserStats(userId, updatedStats);
  }

  // Call this after user leaves feedback
  Future<void> addUserFeedback({
    required String userId,
    required int rating,
    required String comment,
  }) async {
    final stats = await fetchUserStats(userId);
    if (stats == null) return;
    final now = DateTime.now();
    final newFeedback = List<UserFeedback>.from(stats.feedback)
      ..insert(0, UserFeedback(date: now, rating: rating, comment: comment));
    final updatedStats = stats.copyWith(feedback: newFeedback);
    await updateUserStats(userId, updatedStats);
  }
}
