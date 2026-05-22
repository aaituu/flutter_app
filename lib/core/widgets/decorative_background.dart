import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class DecorativeBackground extends StatefulWidget {
  const DecorativeBackground({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  State<DecorativeBackground> createState() => _DecorativeBackgroundState();
}

class _DecorativeBackgroundState extends State<DecorativeBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final drift = (_controller.value - 0.5) * 18;
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFF6FFF6), Color(0xFFEFF7FF), Color(0xFFFFFBF2)],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: 72 + drift,
                right: -24,
                child: _SoftShape(
                  width: 128,
                  height: 58,
                  color: AppTheme.lime.withValues(alpha: 0.30),
                  angle: -0.22,
                ),
              ),
              Positioned(
                top: 230 - drift,
                left: -42,
                child: _SoftShape(
                  width: 134,
                  height: 68,
                  color: AppTheme.sky.withValues(alpha: 0.12),
                  angle: 0.26,
                ),
              ),
              Positioned(
                bottom: 82 + drift,
                right: 26,
                child: _SoftShape(
                  width: 92,
                  height: 44,
                  color: AppTheme.coral.withValues(alpha: 0.12),
                  angle: 0.36,
                ),
              ),
              Padding(padding: widget.padding, child: widget.child),
            ],
          ),
        );
      },
    );
  }
}

class _SoftShape extends StatelessWidget {
  const _SoftShape({
    required this.width,
    required this.height,
    required this.color,
    required this.angle,
  });

  final double width;
  final double height;
  final Color color;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }
}
