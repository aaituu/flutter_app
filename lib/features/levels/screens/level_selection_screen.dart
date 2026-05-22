import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/section_card.dart';
import '../../../features/auth/providers/session_provider.dart';

class LevelSelectionScreen extends StatelessWidget {
  const LevelSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final levels = session.repository.learningRepository.levels;

    return Scaffold(
      appBar: AppBar(title: const Text('Выбери уровень')),
      body: GridView.builder(
        padding: const EdgeInsets.all(18),
        itemCount: levels.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: MediaQuery.sizeOf(context).width > 540 ? 3 : 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 0.9,
        ),
        itemBuilder: (context, index) {
          final level = levels[index];
          final selected = session.progress.selectedLevel == level.id;
          final progress = session.levelProgress(level.id);
          return InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () async {
              await session.selectLevel(level.id);
              if (context.mounted) {
                Navigator.of(context).pop();
              }
            },
            child: SectionCard(
              color: selected ? AppTheme.primaryGreen : Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundColor: selected
                        ? Colors.white.withValues(alpha: 0.22)
                        : Color(level.colorValue).withValues(alpha: 0.14),
                    foregroundColor:
                        selected ? Colors.white : Color(level.colorValue),
                    child: Text(
                      level.id,
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    level.title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: selected ? Colors.white : null,
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    level.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected
                          ? Colors.white.withValues(alpha: 0.86)
                          : Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: progress,
                    color: selected ? AppTheme.lime : Color(level.colorValue),
                    backgroundColor: selected
                        ? Colors.white.withValues(alpha: 0.25)
                        : Colors.grey.shade200,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
