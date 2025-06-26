import 'package:flutter/material.dart';

class StreakWidget extends StatelessWidget {
  final int streakCount;
  const StreakWidget({super.key, required this.streakCount});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.local_fire_department, color: Colors.orange),
        const SizedBox(width: 4),
        Text('Streak: $streakCount days', style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
