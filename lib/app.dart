import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/onboarding_screen.dart';
import 'features/auth/screens/register_screen.dart';
import 'features/auth/screens/splash_screen.dart';
import 'features/dictionary/screens/dictionary_screen.dart';
import 'features/flashcards/screens/flashcards_screen.dart';
import 'features/home/screens/home_screen.dart';
import 'features/health/screens/health_screen.dart';
import 'features/auth/providers/session_provider.dart';
import 'features/lessons/screens/lesson_screen.dart';
import 'features/levels/screens/learning_path_screen.dart';
import 'features/levels/screens/level_selection_screen.dart';
import 'features/profile/screens/profile_screen.dart';
import 'features/progress/screens/progress_screen.dart';
import 'features/quiz/screens/quiz_screen.dart';
import 'features/rewards/screens/rewards_screen.dart';
import 'features/settings/screens/settings_screen.dart';

class LinguaBoostApp extends StatelessWidget {
  const LinguaBoostApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SessionProvider>(
      builder: (context, session, _) {
        return MaterialApp(
          title: 'LinguaBoost',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode:
              session.progress.useDarkTheme ? ThemeMode.dark : ThemeMode.light,
          initialRoute: AppRoutes.splash,
          routes: {
            AppRoutes.splash: (_) => const SplashScreen(),
            AppRoutes.onboarding: (_) => const OnboardingScreen(),
            AppRoutes.login: (_) => const LoginScreen(),
            AppRoutes.register: (_) => const RegisterScreen(),
            AppRoutes.home: (_) => const HomeScreen(),
            AppRoutes.levels: (_) => const LevelSelectionScreen(),
            AppRoutes.path: (_) => const LearningPathScreen(),
            AppRoutes.lesson: (_) => const LessonScreen(),
            AppRoutes.quiz: (_) => const QuizScreen(),
            AppRoutes.flashcards: (_) => const FlashcardsScreen(),
            AppRoutes.dictionary: (_) => const DictionaryScreen(),
            AppRoutes.progress: (_) => const ProgressScreen(),
            AppRoutes.profile: (_) => const ProfileScreen(),
            AppRoutes.rewards: (_) => const RewardsScreen(),
            AppRoutes.settings: (_) => const SettingsScreen(),
            AppRoutes.health: (_) => const HealthScreen(),
          },
        );
      },
    );
  }
}
