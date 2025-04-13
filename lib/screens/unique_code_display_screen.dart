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

          final productDocs = snapshot.data?.docs;
          if (productDocs == null || productDocs.isEmpty) {
            return const Center(child: Text("No unique numbers found."));
          }

          return ListView.builder(
            itemCount: productDocs.length,
            itemBuilder: (context, index) {
              final productData = productDocs[index].data() as Map<String, dynamic>?;

              if (productData == null) {
                return const ListTile(
                  title: Text("Invalid product data"),
                );
              }

              final uniqueNumber = productData['uniqueNumber'] ?? 'N/A';
              final productName = productData['name'] ?? 'Unnamed Product';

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
