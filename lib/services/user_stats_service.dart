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
}
