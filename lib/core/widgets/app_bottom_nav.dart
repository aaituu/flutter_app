import 'package:flutter/material.dart';

import '../constants/app_routes.dart';
import '../theme/app_theme.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
  });

  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      indicatorColor: AppTheme.primaryGreen.withValues(alpha: 0.16),
      onDestinationSelected: (index) {
        final route = switch (index) {
          0 => AppRoutes.home,
          1 => AppRoutes.path,
          2 => AppRoutes.flashcards,
          3 => AppRoutes.health,
          4 => AppRoutes.profile,
          _ => AppRoutes.home,
        };
        final current = ModalRoute.of(context)?.settings.name;
        if (current == route) {
          return;
        }
        Navigator.of(context).pushNamedAndRemoveUntil(route, (route) {
          return route.settings.name == AppRoutes.home;
        });
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Дом',
        ),
        NavigationDestination(
          icon: Icon(Icons.route_outlined),
          selectedIcon: Icon(Icons.route),
          label: 'Путь',
        ),
        NavigationDestination(
          icon: Icon(Icons.style_outlined),
          selectedIcon: Icon(Icons.style),
          label: 'Карточки',
        ),
        NavigationDestination(
          icon: Icon(Icons.favorite_border),
          selectedIcon: Icon(Icons.favorite),
          label: 'Жизни',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Профиль',
        ),
      ],
    );
  }
}
