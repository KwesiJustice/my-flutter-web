import 'package:flutter/material.dart';

class RecentActivityWidget extends StatelessWidget {
  final List<Map<String, dynamic>> recentItems;
  const RecentActivityWidget({super.key, required this.recentItems});

  @override
  Widget build(BuildContext context) {
    if (recentItems.isEmpty) {
      return const Text('No recent activity.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Recent Activity:', style: TextStyle(fontWeight: FontWeight.bold)),
        ...recentItems.take(3).map((item) => ListTile(
              leading: const Icon(Icons.qr_code),
              title: Text(item['name'] ?? 'Unknown'),
              subtitle: Text('ID: ${item['id']}'),
            )),
      ],
    );
  }
}
