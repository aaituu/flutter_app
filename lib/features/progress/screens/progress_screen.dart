import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/progress_calculator.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/stat_chip.dart';
import '../../../data/models/vocabulary_word.dart';
import '../../../features/auth/providers/session_provider.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final progress = session.progress;
    final levels = session.repository.learningRepository.levels;
    final completedLevels = ProgressCalculator.completedLevelCount(
      levels: levels,
      completedLessonIds: progress.completedLessonIds,
    );
    final accuracy = ProgressCalculator.quizAccuracy(
      correctAnswers: progress.quizCorrectAnswers,
      totalAnswers: progress.quizTotalAnswers,
    );
    final weakTopics = progress.weakTopicMistakes.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final weakWords = progress.difficultWordIds
        .map(session.repository.learningRepository.wordById)
        .whereType<VocabularyWord>()
        .toList();
    final favoriteWords = progress.favoriteWordIds
        .map(session.repository.learningRepository.wordById)
        .whereType<VocabularyWord>()
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Прогресс')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              StatChip(
                icon: Icons.bolt,
                label: 'опыт',
                value: '${progress.totalXp}',
                color: AppTheme.sky,
              ),
              StatChip(
                icon: Icons.task_alt,
                label: 'уроки',
                value: '${progress.completedLessonIds.length}',
                color: AppTheme.primaryGreen,
              ),
              StatChip(
                icon: Icons.workspace_premium,
                label: 'уровни',
                value: '$completedLevels',
                color: AppTheme.coral,
              ),
              StatChip(
                icon: Icons.local_fire_department,
                label: 'серия',
                value: '${progress.streak}',
                color: Colors.deepPurple,
              ),
            ],
          ),
          const SizedBox(height: 18),
          SectionCard(
            child: Row(
              children: [
                SizedBox.square(
                  dimension: 112,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: accuracy),
                    duration: const Duration(milliseconds: 700),
                    builder: (context, value, _) {
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: value,
                            strokeWidth: 10,
                            color: AppTheme.primaryGreen,
                            backgroundColor: Colors.grey.shade200,
                          ),
                          Text(
                            '${(value * 100).round()}%',
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 22,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Точность квизов',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${progress.quizCorrectAnswers}/${progress.quizTotalAnswers} правильных ответов',
                      ),
                    ],
                  ),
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
                  'Прогресс уровней',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 14),
                for (final level in levels) ...[
                  _LevelBar(
                    label: level.id,
                    value: ProgressCalculator.levelProgress(
                      level: level,
                      completedLessonIds: progress.completedLessonIds,
                    ),
                    color: Color(level.colorValue),
                  ),
                  if (level != levels.last) const SizedBox(height: 14),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Слабые темы',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                if (weakTopics.isEmpty)
                  const Text(
                      'Слабых тем пока нет. Пройди квиз, чтобы собрать данные.')
                else
                  for (final entry in weakTopics.take(5))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.trending_down),
                      title: Text(entry.key),
                      trailing: Text('${entry.value} ошибок'),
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
                  'Сохранённые слова',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                if (weakWords.isEmpty && favoriteWords.isEmpty)
                  const Text('Избранные и сложные слова появятся здесь.')
                else ...[
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final word in favoriteWords.take(8))
                        Chip(
                          avatar: const Icon(Icons.star, size: 18),
                          label: Text(word.english),
                        ),
                      for (final word in weakWords.take(8))
                        Chip(
                          avatar: const Icon(Icons.flag_outlined, size: 18),
                          label: Text(word.english),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelBar extends StatelessWidget {
  const _LevelBar({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 38,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
        ),
        Expanded(
          child: LinearProgressIndicator(
            value: value,
            color: color,
            minHeight: 10,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(width: 10),
        Text('${(value * 100).round()}%'),
      ],
    );
  }
}
