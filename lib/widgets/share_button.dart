import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class ShareButton extends StatefulWidget {
  const ShareButton({
    super.key,
    required this.text,
    this.subject,
    this.icon,
    this.tooltip = 'Share',
    this.onError,
    this.onSuccess,
  });

  final String text;
  final String? subject;
  final IconData? icon;
  final String tooltip;
  final void Function(Exception error)? onError;
  final VoidCallback? onSuccess;

  @override
  State<ShareButton> createState() => _ShareButtonState();
}

class _ShareButtonState extends State<ShareButton> {
  bool _isSharing = false;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(widget.icon ?? Icons.share, semanticLabel: widget.tooltip),
      tooltip: widget.tooltip,
      onPressed: _isSharing
          ? null
          : () async {
              setState(() => _isSharing = true);
              final scaffoldCtx = context;
              try {
                await Share.share(widget.text, subject: widget.subject);
                widget.onSuccess?.call();
              } catch (e) {
                widget.onError?.call(e is Exception ? e : Exception(e.toString()));
                ScaffoldMessenger.of(scaffoldCtx).showSnackBar(
                  SnackBar(content: Text('Failed to share: $e')),
                );
              } finally {
                if (mounted) setState(() => _isSharing = false);
              }
            },
    );
  }
}
