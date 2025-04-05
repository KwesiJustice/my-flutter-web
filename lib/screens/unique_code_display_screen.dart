import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UniqueNumberDisplayScreen extends StatelessWidget {
  const UniqueNumberDisplayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Unique Numbers")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('products').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                "An error occurred: ${snapshot.error}",
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No unique numbers found."));
          }

          final products = snapshot.data!.docs;

          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index].data() as Map<String, dynamic>;
              final uniqueNumber = product['uniqueNumber'];
              final productName = product['name'];

              return ListTile(
                title: Text("Product: $productName"),
                subtitle: Text("Unique Number: $uniqueNumber"),
              );
            },
          );
        },
      ),
    );
  }
}
