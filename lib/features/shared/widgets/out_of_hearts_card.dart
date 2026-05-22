import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/section_card.dart';
import '../../auth/providers/session_provider.dart';

class OutOfHeartsCard extends StatelessWidget {
  const OutOfHeartsCard({
    super.key,
    this.onRestored,
    this.compact = false,
  });

  final VoidCallback? onRestored;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final remaining = session.heartRecoveryRemaining;
    final minutes = remaining == null ? 0 : (remaining.inSeconds / 60).ceil();
    final canUseGems = session.progress.gems >= AppConstants.heartRefillGemCost;

    return SectionCard(
      color: const Color(0xFFFFF7F4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: AppTheme.coral,
                foregroundColor: Colors.white,
                child: Icon(Icons.favorite),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Жизни закончились',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            minutes > 0
                ? 'Следующая жизнь восстановится примерно через $minutes мин. Можно пройти повторение или потратить кристаллы.'
                : 'Проверь таймер или восстанови жизни, чтобы продолжить.',
          ),
          const SizedBox(height: 16),
          if (!compact)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  avatar: const Icon(Icons.diamond_outlined, size: 18),
                  label: Text('${session.progress.gems} кристаллов'),
                ),
                Chip(
                  avatar: const Icon(Icons.timer_outlined, size: 18),
                  label: Text(minutes > 0 ? '$minutes мин' : 'Скоро'),
                ),
              ],
            ),
          if (!compact) const SizedBox(height: 16),
          PrimaryButton(
            label: 'Повторить и вернуть жизнь',
            icon: Icons.replay_circle_filled_outlined,
            onPressed: () async {
              await session.completeReviewPractice();
              if (context.mounted) {
                onRestored?.call();
              }
            },
          ),
          const SizedBox(height: 10),
          FilledButton.tonalIcon(
            onPressed: canUseGems
                ? () async {
                    final restored = await session.restoreHeartsWithGems();
                    if (context.mounted && restored) {
                      onRestored?.call();
                    }
                  }
                : null,
            icon: const Icon(Icons.diamond_outlined),
            label: Text('Восстановить за ${AppConstants.heartRefillGemCost}'),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => session.applyHeartRecovery(),
            icon: const Icon(Icons.refresh),
            label: const Text('Проверить таймер'),
          ),
        ],
      ),
    );
  }
}

Future<void> showOutOfHeartsDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        insetPadding: const EdgeInsets.all(20),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: OutOfHeartsCard(
            onRestored: () => Navigator.of(dialogContext).pop(),
          ),
        ),
      );
    },
  );
}
