import 'package:flutter/material.dart';

class BadgeWidget extends StatelessWidget {
  final String label;
  final IconData icon;
  const BadgeWidget({super.key, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, color: Colors.white, size: 18),
      label: Text(label, style: const TextStyle(color: Colors.white)),
      backgroundColor: Colors.blueAccent,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    );
  }
}
