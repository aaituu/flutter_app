import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/decorative_background.dart';
import '../../../core/widgets/feature_tile.dart';
import '../../../core/widgets/section_card.dart';
import '../../../data/models/lesson.dart';
import '../../../features/auth/providers/session_provider.dart';
import '../../../features/home/widgets/progress_header.dart';
import '../../../features/lessons/widgets/lesson_path_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final user = session.user;
    final level = session.repository.learningRepository.levelById(
      session.progress.selectedLevel,
    );
    final lessons = level.lessons.take(5).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('LinguaBoost'),
        actions: [
          IconButton(
            tooltip: 'Достижения',
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.rewards),
            icon: const Icon(Icons.workspace_premium_outlined),
          ),
          IconButton(
            tooltip: 'Профиль',
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.profile),
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
      body: DecorativeBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
            children: [
              ProgressHeader(
                name: user?.name.isNotEmpty == true ? user!.name : 'Ученик',
                progress: session.progress,
              ),
              if (session.progress.practiceRemindersEnabled) ...[
                const SizedBox(height: 12),
                _PracticeReminderCard(
                  todayXp: session.progress.todayXp,
                  dailyGoal: session.progress.dailyGoal,
                ),
              ],
              const SizedBox(height: 18),
              _CurrentLevelCard(
                levelTitle: level.title,
                progress: session.levelProgress(level.id),
                onChangeLevel: () =>
                    Navigator.of(context).pushNamed(AppRoutes.levels),
              ),
              const SizedBox(height: 22),
              _SectionTitle(
                title: 'Путь сегодня',
                action: 'Открыть',
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.path),
              ),
              const SizedBox(height: 10),
              SectionCard(
                child: Column(
                  children: [
                    for (final lesson in lessons) ...[
                      LessonPathButton(
                        title: lesson.title,
                        subtitle: lesson.description,
                        isLocked: !session.isLessonUnlocked(lesson),
                        isCompleted: session.isLessonCompleted(lesson.id),
                        onTap: () => _openLesson(context, lesson),
                      ),
                      if (lesson != lessons.last) const Divider(height: 28),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'Практика',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              GridView.count(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                crossAxisCount: MediaQuery.sizeOf(context).width > 520 ? 4 : 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.05,
                children: [
                  FeatureTile(
                    icon: Icons.style_outlined,
                    title: 'Карточки',
                    subtitle: 'Случайные слова уровня',
                    color: AppTheme.sky,
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.flashcards),
                  ),
                  FeatureTile(
                    icon: Icons.menu_book_outlined,
                    title: 'Словарь',
                    subtitle: 'Поиск и избранное',
                    color: AppTheme.primaryGreen,
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.dictionary),
                  ),
                  FeatureTile(
                    icon: Icons.insights_outlined,
                    title: 'Прогресс',
                    subtitle: 'Опыт, точность, темы',
                    color: AppTheme.coral,
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.progress),
                  ),
                  FeatureTile(
                    icon: Icons.settings_outlined,
                    title: 'Настройки',
                    subtitle: 'Цель, жизни, тема',
                    color: Colors.deepPurple,
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.settings),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openLesson(BuildContext context, Lesson lesson) {
    Navigator.of(context).pushNamed(AppRoutes.lesson, arguments: lesson);
  }
}

class _PracticeReminderCard extends StatelessWidget {
  const _PracticeReminderCard({
    required this.todayXp,
    required this.dailyGoal,
  });

  final int todayXp;
  final int dailyGoal;

  @override
  Widget build(BuildContext context) {
    final remaining = (dailyGoal - todayXp).clamp(0, dailyGoal);
    return SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Color(0xFFFFF3C4),
            foregroundColor: Color(0xFFB77900),
            child: Icon(Icons.notifications_active_outlined),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              remaining == 0
                  ? 'Цель на сегодня выполнена. Отличный темп!'
                  : 'До дневной цели осталось $remaining опыта.',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrentLevelCard extends StatelessWidget {
  const _CurrentLevelCard({
    required this.levelTitle,
    required this.progress,
    required this.onChangeLevel,
  });

  final String levelTitle;
  final double progress;
  final VoidCallback onChangeLevel;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppTheme.primaryGreen.withValues(alpha: 0.14),
            foregroundColor: AppTheme.primaryGreen,
            child: const Icon(Icons.school_rounded),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  levelTitle,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress,
                  borderRadius: BorderRadius.circular(999),
                  minHeight: 9,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          IconButton.filledTonal(
            tooltip: 'Сменить уровень',
            onPressed: onChangeLevel,
            icon: const Icon(Icons.swap_horiz_rounded),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.action,
    required this.onTap,
  });

  final String title;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
        ),
        TextButton(onPressed: onTap, child: Text(action)),
      ],
    );
  }
}
