import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

class SimpleConfetti extends StatefulWidget {
  final bool play;
  const SimpleConfetti({super.key, required this.play});

  @override
  State<SimpleConfetti> createState() => _SimpleConfettiState();
}

class _SimpleConfettiState extends State<SimpleConfetti> {
  late ConfettiController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ConfettiController(duration: const Duration(seconds: 2));
    if (widget.play) _controller.play();
  }

  @override
  void didUpdateWidget(SimpleConfetti oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.play) {
      _controller.play();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConfettiWidget(
        confettiController: _controller,
        blastDirectionality: BlastDirectionality.explosive,
        shouldLoop: false,
        colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange],
      ),
    );
  }
}
