import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class PurchaseHistoryScreen extends StatelessWidget {
  const PurchaseHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Purchase History')),
        body: const Center(child: Text('Please log in to view your purchase history.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Purchase History')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('sales')
            .where('customerId', isEqualTo: uid)
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No purchases found.'));
          }

          final sales = snapshot.data!.docs;
          return ListView.builder(
            itemCount: sales.length,
            itemBuilder: (context, index) {
              final data = sales[index].data() as Map<String, dynamic>;
              final items = (data['items'] as List<dynamic>).map((item) => item['name']).join(', ');
              final total = data['total'] ?? 0;
              final timestamp = (data['timestamp'] as Timestamp).toDate();
              return ListTile(
                title: Text('Items: $items'),
                subtitle: Text('Total: GHS$total • ${timestamp.toLocal()}'),
              );
            },
          );
        },
      ),
    );
  }
}