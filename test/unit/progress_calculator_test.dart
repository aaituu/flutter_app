import 'package:flutter_test/flutter_test.dart';
import 'package:linguaboost/core/utils/progress_calculator.dart';
import 'package:linguaboost/data/repositories/learning_repository.dart';

void main() {
  group('ProgressCalculator', () {
    test('locks lessons until the previous lesson is complete', () {
      const lessonIds = ['l1', 'l2', 'l3'];

      expect(
        ProgressCalculator.isLessonUnlocked(
          orderedLessonIds: lessonIds,
          completedLessonIds: {},
          lessonId: 'l1',
        ),
        isTrue,
      );
      expect(
        ProgressCalculator.isLessonUnlocked(
          orderedLessonIds: lessonIds,
          completedLessonIds: {},
          lessonId: 'l2',
        ),
        isFalse,
      );
      expect(
        ProgressCalculator.isLessonUnlocked(
          orderedLessonIds: lessonIds,
          completedLessonIds: {'l1'},
          lessonId: 'l2',
        ),
        isTrue,
      );
    });

    test('calculates level completion percent', () {
      final repository = LearningRepository();
      final level = repository.levelById('A1');
      final completed =
          level.lessons.take(3).map((lesson) => lesson.id).toSet();

      expect(
        ProgressCalculator.levelProgress(
          level: level,
          completedLessonIds: completed,
        ),
        closeTo(3 / 15, 0.001),
      );
    });

    test('increments streak only when the last study day was yesterday', () {
      final today = DateTime(2026, 5, 22);

      expect(
        ProgressCalculator.streakForStudyDate(
          currentStreak: 4,
          lastStudyDate: DateTime(2026, 5, 21).toIso8601String(),
          now: today,
        ),
        5,
      );

      expect(
        ProgressCalculator.streakForStudyDate(
          currentStreak: 4,
          lastStudyDate: DateTime(2026, 5, 19).toIso8601String(),
          now: today,
        ),
        1,
      );
    });
  });
}
