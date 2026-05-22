import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/animated_pressable.dart';

class LessonPathButton extends StatelessWidget {
  const LessonPathButton({
    super.key,
    required this.title,
    required this.subtitle,
    required this.isLocked,
    required this.isCompleted,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool isLocked;
  final bool isCompleted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = isLocked
        ? Colors.grey.shade400
        : isCompleted
            ? AppTheme.sky
            : AppTheme.primaryGreen;
    final icon = isLocked
        ? Icons.lock_rounded
        : isCompleted
            ? Icons.check_rounded
            : Icons.play_arrow_rounded;

    return Semantics(
      label: isLocked ? 'Закрытый урок' : 'Открытый урок',
      child: AnimatedPressable(
        onTap: isLocked ? null : onTap,
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 74,
              height: 74,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                boxShadow: isLocked
                    ? []
                    : [
                        BoxShadow(
                          color: color.withValues(alpha: 0.28),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
              ),
              child: Icon(icon, color: Colors.white, size: 34),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isLocked
                        ? 'Закрыто'
                        : isCompleted
                            ? 'Пройдено'
                            : 'Начать',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
