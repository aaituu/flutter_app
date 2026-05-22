import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../data/models/lesson.dart';
import '../../../features/auth/providers/session_provider.dart';
import '../../../features/lessons/widgets/lesson_path_button.dart';

class LearningPathScreen extends StatelessWidget {
  const LearningPathScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final level = session.repository.learningRepository.levelById(
      session.progress.selectedLevel,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('Путь ${level.id}'),
        actions: [
          IconButton(
            tooltip: 'Сменить уровень',
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.levels),
            icon: const Icon(Icons.layers_outlined),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 34),
        itemCount: level.units.length,
        itemBuilder: (context, unitIndex) {
          final unit = level.units[unitIndex];
          return Padding(
            padding: const EdgeInsets.only(bottom: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Color(level.colorValue).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Color(level.colorValue),
                        foregroundColor: Colors.white,
                        child: Text('${unitIndex + 1}'),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              unit.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                            Text(unit.description),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                for (final lesson in unit.lessons) ...[
                  Padding(
                    padding: EdgeInsets.only(
                      left: _indentFor(unit.lessons.indexOf(lesson)),
                      right: _indentFor(unit.lessons.indexOf(lesson))
                          .clamp(0, 36)
                          .toDouble(),
                    ),
                    child: LessonPathButton(
                      title: lesson.title,
                      subtitle: '${lesson.kindLabel} · ${lesson.xp} XP',
                      isLocked: !session.isLessonUnlocked(lesson),
                      isCompleted: session.isLessonCompleted(lesson.id),
                      onTap: () => _openLesson(context, lesson),
                    ),
                  ),
                  if (lesson != unit.lessons.last)
                    Padding(
                      padding: const EdgeInsets.only(left: 36),
                      child: SizedBox(
                        height: 28,
                        child: VerticalDivider(
                          thickness: 3,
                          color: AppTheme.primaryGreen.withValues(alpha: 0.18),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  double _indentFor(int index) {
    const pattern = [0.0, 34.0, 68.0, 34.0, 0.0];
    return pattern[index % pattern.length];
  }

  void _openLesson(BuildContext context, Lesson lesson) {
    Navigator.of(context).pushNamed(AppRoutes.lesson, arguments: lesson);
  }
}
