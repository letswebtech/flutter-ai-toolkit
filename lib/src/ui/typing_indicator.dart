import 'package:flutter/material.dart';

/// A typing indicator animation widget
class TypingIndicator extends StatefulWidget {
  final Color? dotColor;
  final double dotSize;
  final Duration animationDuration;

  const TypingIndicator({
    super.key,
    this.dotColor,
    this.dotSize = 8.0,
    this.animationDuration = const Duration(milliseconds: 600),
  });

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.dotColor ?? Theme.of(context).primaryColor;

    return Container(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (index) {
          return Padding(
            padding: EdgeInsets.only(
              left: index > 0 ? 4 : 0,
            ),
            child: _TypingDot(
              controller: _controller,
              color: color,
              size: widget.dotSize,
              delay: index * 0.2,
            ),
          );
        }),
      ),
    );
  }
}

class _TypingDot extends StatelessWidget {
  final AnimationController controller;
  final Color color;
  final double size;
  final double delay;

  const _TypingDot({
    required this.controller,
    required this.color,
    required this.size,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final value = ((controller.value - delay) % 1.0).clamp(0.0, 1.0);
        final scale = 1.0 + (0.5 * (0.5 - (value - 0.5).abs()) * 2);

        return Transform.scale(
          scale: scale,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.5 + (0.5 * scale)),
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }
}
