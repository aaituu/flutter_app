import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class LogoMark extends StatelessWidget {
  const LogoMark({
    super.key,
    this.size = 88,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppTheme.lime, AppTheme.primaryGreen],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryGreen.withValues(alpha: 0.28),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Center(
              child: Text(
                'LB',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: size * 0.34,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          Positioned(
            right: size * 0.04,
            top: size * 0.08,
            child: Icon(
              Icons.auto_awesome,
              size: size * 0.24,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
