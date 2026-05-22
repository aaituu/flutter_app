import '../../data/models/learning_level.dart';

class ProgressCalculator {
  static bool isLessonUnlocked({
    required List<String> orderedLessonIds,
    required Set<String> completedLessonIds,
    required String lessonId,
  }) {
    final index = orderedLessonIds.indexOf(lessonId);
    if (index < 0) {
      return false;
    }
    if (completedLessonIds.contains(lessonId)) {
      return true;
    }
    if (index == 0) {
      return true;
    }
    return completedLessonIds.contains(orderedLessonIds[index - 1]);
  }

  static double levelProgress({
    required LearningLevel level,
    required Set<String> completedLessonIds,
  }) {
    final lessons = level.lessons;
    if (lessons.isEmpty) {
      return 0;
    }
    final completed = lessons
        .where((lesson) => completedLessonIds.contains(lesson.id))
        .length;
    return completed / lessons.length;
  }

  static int completedLevelCount({
    required List<LearningLevel> levels,
    required Set<String> completedLessonIds,
  }) {
    return levels
        .where((level) =>
            levelProgress(
              level: level,
              completedLessonIds: completedLessonIds,
            ) >=
            1)
        .length;
  }

  static int streakForStudyDate({
    required int currentStreak,
    required String? lastStudyDate,
    required DateTime now,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    if (lastStudyDate == null || lastStudyDate.isEmpty) {
      return 1;
    }

    final parsed = DateTime.tryParse(lastStudyDate);
    if (parsed == null) {
      return 1;
    }

    final last = DateTime(parsed.year, parsed.month, parsed.day);
    if (last == today) {
      return currentStreak;
    }
    if (last == today.subtract(const Duration(days: 1))) {
      return currentStreak + 1;
    }
    return 1;
  }

  static double dailyGoalProgress({
    required int todayXp,
    required int dailyGoal,
  }) {
    if (dailyGoal <= 0) {
      return 1;
    }
    return (todayXp / dailyGoal).clamp(0, 1).toDouble();
  }

  static double quizAccuracy({
    required int correctAnswers,
    required int totalAnswers,
  }) {
    if (totalAnswers <= 0) {
      return 0;
    }
    return correctAnswers / totalAnswers;
  }
}
