import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/decorative_background.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/section_card.dart';
import '../../auth/providers/session_provider.dart';

class HealthScreen extends StatelessWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final remaining = session.heartRecoveryRemaining;
    final minutes = remaining == null ? 0 : (remaining.inSeconds / 60).ceil();
    final full = session.progress.hearts >= AppConstants.maxHearts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Жизни'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                const Icon(Icons.diamond_outlined, color: AppTheme.sky),
                const SizedBox(width: 4),
                Text(
                  '${session.progress.gems}',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 3),
      body: DecorativeBackground(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            SectionCard(
              child: Column(
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.86, end: 1),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.elasticOut,
                    builder: (context, value, child) =>
                        Transform.scale(scale: value, child: child),
                    child: SizedBox.square(
                      dimension: 190,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: session.progress.hearts /
                                AppConstants.maxHearts,
                            strokeWidth: 14,
                            color: AppTheme.coral,
                            backgroundColor: Colors.grey.shade200,
                          ),
                          const Icon(
                            Icons.favorite,
                            size: 86,
                            color: AppTheme.coral,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    full
                        ? 'Полные жизни'
                        : '${session.progress.hearts}/${AppConstants.maxHearts} жизней',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppTheme.coral,
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    full
                        ? 'Можно начинать любой открытый квиз.'
                        : 'Следующая жизнь восстановится примерно через $minutes мин.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _HealthActionCard(
                    icon: Icons.replay_circle_filled_outlined,
                    title: '+1 жизнь',
                    subtitle: 'Практика',
                    onTap: session.completeReviewPractice,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _HealthActionCard(
                    icon: Icons.diamond_outlined,
                    title: 'Полный запас',
                    subtitle: '${AppConstants.heartRefillGemCost} кристаллов',
                    onTap:
                        session.progress.gems >= AppConstants.heartRefillGemCost
                            ? session.restoreHeartsWithGems
                            : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Проверить таймер',
              icon: Icons.timer_outlined,
              onPressed: () => session.applyHeartRecovery(),
            ),
          ],
        ),
      ),
    );
  }
}

class _HealthActionCard extends StatelessWidget {
  const _HealthActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: SectionCard(
        color: onTap == null ? Colors.grey.shade100 : Colors.white,
        child: Column(
          children: [
            Icon(
              icon,
              color: onTap == null ? Colors.grey : AppTheme.primaryGreen,
              size: 34,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
