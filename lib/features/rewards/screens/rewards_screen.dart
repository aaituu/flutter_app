import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/progress_calculator.dart';
import '../../../core/widgets/section_card.dart';
import '../../../data/models/achievement.dart';
import '../../../features/auth/providers/session_provider.dart';

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final achievements = session.achievements();
    final levels = session.repository.learningRepository.levels;

    return Scaffold(
      appBar: AppBar(title: const Text('Достижения')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          Text(
            'Достижения',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          for (final achievement in achievements) ...[
            _AchievementCard(achievement: achievement),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 10),
          Text(
            'Карты уровней',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          for (final level in levels) ...[
            _CertificateCard(
              levelId: level.id,
              progress: ProgressCalculator.levelProgress(
                level: level,
                completedLessonIds: session.progress.completedLessonIds,
              ),
              color: Color(level.colorValue),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({required this.achievement});

  final Achievement achievement;

  @override
  Widget build(BuildContext context) {
    final color = achievement.isUnlocked ? AppTheme.primaryGreen : Colors.grey;
    return AnimatedScale(
      scale: achievement.isUnlocked ? 1 : 0.98,
      duration: const Duration(milliseconds: 260),
      child: SectionCard(
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: color.withValues(alpha: 0.14),
              foregroundColor: color,
              child: Icon(achievement.icon),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    achievement.title,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 4),
                  Text(achievement.description),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: achievement.progress,
                    color: color,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              achievement.isUnlocked ? Icons.check_circle : Icons.lock_outline,
              color: color,
            ),
          ],
        ),
      ),
    );
  }
}

class _CertificateCard extends StatelessWidget {
  const _CertificateCard({
    required this.levelId,
    required this.progress,
    required this.color,
  });

  final String levelId;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final unlocked = progress >= 1;
    return SectionCard(
      color: unlocked ? color : Colors.white,
      child: Row(
        children: [
          Icon(
            unlocked ? Icons.workspace_premium : Icons.lock_outline,
            color: unlocked ? Colors.white : Colors.grey,
            size: 42,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Карта завершения $levelId',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: unlocked ? Colors.white : null,
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  unlocked
                      ? 'Сертификат открыт'
                      : '${(progress * 100).round()}% выполнено',
                  style: TextStyle(
                    color: unlocked
                        ? Colors.white.withValues(alpha: 0.86)
                        : Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
