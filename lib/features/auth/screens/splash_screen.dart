import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/widgets/logo_mark.dart';
import '../providers/session_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  bool _navigated = false;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();

    if (!session.isLoading && !_navigated) {
      _navigated = true;
      final navigator = Navigator.of(context);
      Future<void>.delayed(const Duration(milliseconds: 900), () {
        if (!mounted) {
          return;
        }
        final route = !session.hasSeenOnboarding
            ? AppRoutes.onboarding
            : session.isAuthenticated
                ? AppRoutes.home
                : AppRoutes.login;
        navigator.pushReplacementNamed(route);
      });
    }

    return Scaffold(
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.84, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.elasticOut,
          builder: (context, value, child) {
            return Transform.scale(scale: value, child: child);
          },
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LogoMark(size: 108),
              SizedBox(height: 20),
              Text(
                'LinguaBoost',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
              ),
              SizedBox(height: 8),
              Text('Учи английский короткими яркими шагами'),
            ],
          ),
        ),
      ),
    );
  }
}
