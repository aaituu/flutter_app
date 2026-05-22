import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/progress_calculator.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/feature_tile.dart';
import '../../../core/widgets/section_card.dart';
import '../../../features/auth/providers/session_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final user = session.user;
    final achievements = session.achievements();
    final unlocked = achievements.where((item) => item.isUnlocked).length;
    final accuracy = ProgressCalculator.quizAccuracy(
      correctAnswers: session.progress.quizCorrectAnswers,
      totalAnswers: session.progress.quizTotalAnswers,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      bottomNavigationBar: const AppBottomNav(currentIndex: 4),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          SectionCard(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundColor:
                      AppTheme.primaryGreen.withValues(alpha: 0.14),
                  foregroundColor: AppTheme.primaryGreen,
                  child: Text(
                    (user?.name.isNotEmpty == true ? user!.name[0] : 'L')
                        .toUpperCase(),
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  user?.name ?? 'Ученик',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(user?.email ?? 'Локальный аккаунт'),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    Chip(
                        label:
                            Text('Уровень ${session.progress.selectedLevel}')),
                    Chip(
                        label:
                            Text(user?.learningMode ?? 'Ежедневная практика')),
                    Chip(
                        label: Text(
                            '$unlocked/${achievements.length} достижений')),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Личный прогресс',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 14),
                _ProgressRow(
                  icon: Icons.bolt,
                  label: 'Опыт',
                  value: '${session.progress.totalXp}',
                ),
                _ProgressRow(
                  icon: Icons.task_alt,
                  label: 'Пройдено уроков',
                  value: '${session.progress.completedLessonIds.length}',
                ),
                _ProgressRow(
                  icon: Icons.style,
                  label: 'Сложные слова',
                  value: '${session.progress.difficultWordIds.length}',
                ),
                _ProgressRow(
                  icon: Icons.star,
                  label: 'Сохранённые слова',
                  value: '${session.progress.favoriteWordIds.length}',
                ),
                _ProgressRow(
                  icon: Icons.track_changes,
                  label: 'Цель на день',
                  value: '${session.progress.dailyGoal} опыта',
                ),
                _ProgressRow(
                  icon: Icons.fact_check_outlined,
                  label: 'Точность квизов',
                  value: '${(accuracy * 100).round()}%',
                ),
                _ProgressRow(
                  icon: Icons.diamond_outlined,
                  label: 'Кристаллы',
                  value: '${session.progress.gems}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.15,
            children: [
              FeatureTile(
                icon: Icons.workspace_premium_outlined,
                title: 'Достижения',
                subtitle: 'Значки и уровни',
                color: AppTheme.coral,
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.rewards),
              ),
              FeatureTile(
                icon: Icons.settings_outlined,
                title: 'Настройки',
                subtitle: 'Цель и аккаунт',
                color: AppTheme.sky,
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.settings),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppTheme.primaryGreen),
      title: Text(label),
      trailing: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.w900),
      ),
    );
  }
}
