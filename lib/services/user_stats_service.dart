import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pos/models/user_stats_model.dart';

class UserStatsService {
  UserStatsService({FirebaseFirestore? firestore}) : firestore = firestore ?? FirebaseFirestore.instance;
  final FirebaseFirestore firestore;

  /// Update user stats in Firestore. Throws on error.
  Future<void> updateUserStats(String userId, UserStats stats) async {
    try {
      await firestore.collection('users').doc(userId).set(
        {'stats': stats.toMap()},
        SetOptions(merge: true),
      );
    } catch (e) {
      print('Error updating user stats: $e');
      rethrow;
    }
  }

  /// Fetch user stats from Firestore. If not found, creates and persists default stats.
  /// Returns the user's stats or throws on error.
  Future<UserStats> fetchOrCreateUserStats(String userId) async {
    try {
      final doc = await firestore.collection('users').doc(userId).get();
      if (doc.exists && doc.data()?['stats'] != null) {
        return UserStats.fromMap(doc.data()!['stats']);
      }
      // Not found: create and persist default stats
      final stats = initial();
      await updateUserStats(userId, stats);
      return stats;
    } catch (e) {
      print('Error fetching or creating user stats: $e');
      rethrow;
    }
  }
}