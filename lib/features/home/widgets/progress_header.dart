import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/progress_calculator.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/stat_chip.dart';
import '../../../data/models/user_progress.dart';

class ProgressHeader extends StatelessWidget {
  const ProgressHeader({
    super.key,
    required this.name,
    required this.progress,
  });

  final String name;
  final UserProgress progress;

  @override
  Widget build(BuildContext context) {
    final daily = ProgressCalculator.dailyGoalProgress(
      todayXp: progress.todayXp,
      dailyGoal: progress.dailyGoal,
    );

    return SectionCard(
      color: AppTheme.primaryGreen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Привет, $name',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Готов к короткой тренировке английского?',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.white.withValues(alpha: 0.88),
                ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StatChip(
                icon: Icons.local_fire_department,
                label: 'серия',
                value: '${progress.streak}',
                color: AppTheme.lime,
              ),
              StatChip(
                icon: Icons.bolt,
                label: 'опыт',
                value: '${progress.totalXp}',
                color: Colors.white,
              ),
              StatChip(
                icon: Icons.favorite,
                label: 'жизни',
                value: '${progress.hearts}',
                color: AppTheme.coral,
              ),
              StatChip(
                icon: Icons.diamond_outlined,
                label: 'кристаллы',
                value: '${progress.gems}',
                color: AppTheme.sky,
              ),
            ],
          ),
          const SizedBox(height: 18),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: daily),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  minHeight: 12,
                  value: value,
                  color: AppTheme.lime,
                  backgroundColor: Colors.white.withValues(alpha: 0.25),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Text(
            '${progress.todayXp}/${progress.dailyGoal} опыта сегодня',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}
