import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class ShareButton extends StatelessWidget {
  final String text;
  final String? subject;
  const ShareButton({super.key, required this.text, this.subject});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.share),
      onPressed: () {
        Share.share(text, subject: subject);
      },
      tooltip: 'Share',
    );
  }
}
