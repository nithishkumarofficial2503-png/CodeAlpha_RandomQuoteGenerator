import 'package:flutter/material.dart';

/// An animated gradient background that subtly shifts colors.
///
/// Uses an [AnimationController] to create a living, breathing
/// background effect. Supports both light and dark mode.
class AnimatedGradientBackground extends StatefulWidget {
  final Widget child;

  const AnimatedGradientBackground({
    super.key,
    required this.child,
  });

  @override
  State<AnimatedGradientBackground> createState() =>
      _AnimatedGradientBackgroundState();
}

class _AnimatedGradientBackgroundState extends State<AnimatedGradientBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.lerp(
                Alignment.topLeft,
                Alignment.topRight,
                _animation.value,
              )!,
              end: Alignment.lerp(
                Alignment.bottomRight,
                Alignment.bottomLeft,
                _animation.value,
              )!,
              colors: isDark
                  ? [
                      Color.lerp(
                        const Color(0xFF1A1A2E),
                        const Color(0xFF16213E),
                        _animation.value,
                      )!,
                      Color.lerp(
                        const Color(0xFF16213E),
                        const Color(0xFF0F3460),
                        _animation.value,
                      )!,
                      Color.lerp(
                        const Color(0xFF0F3460),
                        const Color(0xFF1A1A2E),
                        _animation.value,
                      )!,
                    ]
                  : [
                      Color.lerp(
                        const Color(0xFFF8F7FF),
                        const Color(0xFFEDE7F6),
                        _animation.value,
                      )!,
                      Color.lerp(
                        const Color(0xFFEDE7F6),
                        const Color(0xFFE8EAF6),
                        _animation.value,
                      )!,
                      Color.lerp(
                        const Color(0xFFE8EAF6),
                        const Color(0xFFF3E5F5),
                        _animation.value,
                      )!,
                    ],
            ),
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
