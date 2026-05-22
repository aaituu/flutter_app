import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/progress_calculator.dart';
import '../../../core/utils/quiz_scoring.dart';
import '../../../data/models/achievement.dart';
import '../../../data/models/app_user.dart';
import '../../../data/models/lesson.dart';
import '../../../data/models/user_progress.dart';
import '../../../data/repositories/app_repository.dart';

class SessionProvider extends ChangeNotifier {
  SessionProvider(this._repository);

  final AppRepository _repository;

  bool isLoading = true;
  bool hasSeenOnboarding = false;
  bool _isLoggedIn = false;
  AppUser? user;
  UserProgress progress = UserProgress.initial();
  String? authError;

  bool get isAuthenticated => _isLoggedIn && user != null;
  AppRepository get repository => _repository;
  bool get hasHearts => progress.hearts > 0;

  Duration? get heartRecoveryRemaining {
    if (progress.hearts >= AppConstants.maxHearts) {
      return null;
    }
    final startedAt = progress.heartRecoveryStartedAt;
    if (startedAt == null) {
      return const Duration(minutes: AppConstants.heartRecoveryMinutes);
    }
    final started = DateTime.tryParse(startedAt);
    if (started == null) {
      return const Duration(minutes: AppConstants.heartRecoveryMinutes);
    }
    final interval = const Duration(minutes: AppConstants.heartRecoveryMinutes);
    final elapsed = DateTime.now().difference(started);
    final remainder = elapsed.inSeconds % interval.inSeconds;
    return Duration(seconds: interval.inSeconds - remainder);
  }

  Future<void> load() async {
    hasSeenOnboarding = _repository.hasSeenOnboarding;
    _isLoggedIn = _repository.isLoggedIn;
    user = _repository.readUser();
    progress = _repository.readProgress();

    final today = _dateKey(DateTime.now());
    if (progress.lastStudyDate != today) {
      progress = progress.copyWith(todayXp: 0);
      await _repository.saveProgress(progress);
    }

    await applyHeartRecovery(shouldNotify: false);
    isLoading = false;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    await _repository.completeOnboarding();
    hasSeenOnboarding = true;
    notifyListeners();
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String selectedLevel = 'A1',
  }) async {
    final result = await _repository.register(
      name: name,
      email: email,
      password: password,
      selectedLevel: selectedLevel,
    );
    authError = result.message;
    if (result.success) {
      user = result.user;
      progress = UserProgress.initial(selectedLevel: selectedLevel);
      _isLoggedIn = true;
    }
    notifyListeners();
    return result.success;
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    final result = await _repository.login(email: email, password: password);
    authError = result.message;
    if (result.success) {
      user = result.user;
      progress = _repository.readProgress();
      _isLoggedIn = true;
    }
    notifyListeners();
    return result.success;
  }

  Future<void> logout() async {
    await _repository.logout();
    _isLoggedIn = false;
    notifyListeners();
  }

  Future<void> selectLevel(String levelId) async {
    final updatedUser = (user ??
            AppUser(
              name: 'Ученик',
              email: '',
              password: '',
              selectedLevel: levelId,
            ))
        .copyWith(selectedLevel: levelId);

    user = updatedUser;
    progress = progress.copyWith(selectedLevel: levelId);
    await _repository.saveUser(updatedUser);
    await _repository.saveProgress(progress);
    notifyListeners();
  }

  bool isLessonUnlocked(Lesson lesson) {
    final ordered =
        _repository.learningRepository.orderedLessonIdsForLevel(lesson.levelId);
    return ProgressCalculator.isLessonUnlocked(
      orderedLessonIds: ordered,
      completedLessonIds: progress.completedLessonIds,
      lessonId: lesson.id,
    );
  }

  bool isLessonCompleted(String lessonId) {
    return progress.completedLessonIds.contains(lessonId);
  }

  double levelProgress(String levelId) {
    final level = _repository.learningRepository.levelById(levelId);
    return ProgressCalculator.levelProgress(
      level: level,
      completedLessonIds: progress.completedLessonIds,
    );
  }

  Future<void> registerMistake(String topic) async {
    await applyHeartRecovery(shouldNotify: false);
    final mistakes = Map<String, int>.from(progress.weakTopicMistakes);
    mistakes[topic] = (mistakes[topic] ?? 0) + 1;
    progress = progress.copyWith(
      weakTopicMistakes: mistakes,
    );
    await _repository.saveProgress(progress);
    notifyListeners();
  }

  Future<void> recordQuizMistakes(Iterable<String> topics) async {
    await applyHeartRecovery(shouldNotify: false);
    final mistakes = Map<String, int>.from(progress.weakTopicMistakes);
    for (final topic in topics) {
      mistakes[topic] = (mistakes[topic] ?? 0) + 1;
    }
    progress = progress.copyWith(weakTopicMistakes: mistakes);
    await _repository.saveProgress(progress);
    notifyListeners();
  }

  Future<void> subtractHeartForFailedQuiz() async {
    await applyHeartRecovery(shouldNotify: false);
    final newHearts = max(0, progress.hearts - 1);
    progress = progress.copyWith(
      hearts: newHearts,
      heartRecoveryStartedAt: progress.heartRecoveryStartedAt ??
          (newHearts < AppConstants.maxHearts
              ? DateTime.now().toIso8601String()
              : null),
    );
    await _repository.saveProgress(progress);
    notifyListeners();
  }

  Future<void> completeLesson({
    required Lesson lesson,
    required int correctAnswers,
    required int totalAnswers,
  }) async {
    final completed = Set<String>.from(progress.completedLessonIds);
    final alreadyCompleted = completed.contains(lesson.id);
    completed.add(lesson.id);

    final today = DateTime.now();
    final todayKey = _dateKey(today);
    final xp = alreadyCompleted
        ? 5
        : QuizScoring.xpReward(
            baseXp: lesson.xp,
            correct: correctAnswers,
            total: totalAnswers,
          );

    progress = progress.copyWith(
      completedLessonIds: completed,
      totalXp: progress.totalXp + xp,
      todayXp: progress.todayXp + xp,
      gems: progress.gems + (alreadyCompleted ? 1 : 8),
      streak: ProgressCalculator.streakForStudyDate(
        currentStreak: progress.streak,
        lastStudyDate: progress.lastStudyDate,
        now: today,
      ),
      lastStudyDate: todayKey,
      quizCorrectAnswers: progress.quizCorrectAnswers + correctAnswers,
      quizTotalAnswers: progress.quizTotalAnswers + totalAnswers,
    );

    await _repository.saveProgress(progress);
    notifyListeners();
  }

  Future<void> recordQuizAttempt({
    required int correctAnswers,
    required int totalAnswers,
  }) async {
    progress = progress.copyWith(
      quizCorrectAnswers: progress.quizCorrectAnswers + correctAnswers,
      quizTotalAnswers: progress.quizTotalAnswers + totalAnswers,
    );
    await _repository.saveProgress(progress);
    notifyListeners();
  }

  Future<void> toggleFavoriteWord(String wordId) async {
    final favorites = Set<String>.from(progress.favoriteWordIds);
    favorites.contains(wordId)
        ? favorites.remove(wordId)
        : favorites.add(wordId);
    progress = progress.copyWith(favoriteWordIds: favorites);
    await _repository.saveProgress(progress);
    notifyListeners();
  }

  Future<void> saveFavoriteWord(String wordId) async {
    if (progress.favoriteWordIds.contains(wordId)) {
      return;
    }
    final favorites = Set<String>.from(progress.favoriteWordIds)..add(wordId);
    progress = progress.copyWith(favoriteWordIds: favorites);
    await _repository.saveProgress(progress);
    notifyListeners();
  }

  Future<void> markDifficultWord(String wordId) async {
    final difficult = Set<String>.from(progress.difficultWordIds)..add(wordId);
    progress = progress.copyWith(difficultWordIds: difficult);
    await _repository.saveProgress(progress);
    notifyListeners();
  }

  Future<void> updateDailyGoal(int goal) async {
    progress = progress.copyWith(dailyGoal: goal);
    await _repository.saveProgress(progress);
    notifyListeners();
  }

  Future<void> updateThemeMode(bool useDarkTheme) async {
    progress = progress.copyWith(useDarkTheme: useDarkTheme);
    await _repository.saveProgress(progress);
    notifyListeners();
  }

  Future<void> updatePracticeReminders(bool enabled) async {
    progress = progress.copyWith(practiceRemindersEnabled: enabled);
    await _repository.saveProgress(progress);
    notifyListeners();
  }

  Future<void> updateSoundEffects(bool enabled) async {
    progress = progress.copyWith(soundEffectsEnabled: enabled);
    await _repository.saveProgress(progress);
    notifyListeners();
  }

  Future<void> refillHearts() async {
    progress = progress.copyWith(
      hearts: AppConstants.maxHearts,
      clearHeartRecoveryStartedAt: true,
    );
    await _repository.saveProgress(progress);
    notifyListeners();
  }

  Future<bool> restoreHeartsWithGems() async {
    await applyHeartRecovery(shouldNotify: false);
    if (progress.hearts >= AppConstants.maxHearts) {
      notifyListeners();
      return false;
    }
    if (progress.gems < AppConstants.heartRefillGemCost) {
      notifyListeners();
      return false;
    }
    progress = progress.copyWith(
      hearts: AppConstants.maxHearts,
      gems: progress.gems - AppConstants.heartRefillGemCost,
      clearHeartRecoveryStartedAt: true,
    );
    await _repository.saveProgress(progress);
    notifyListeners();
    return true;
  }

  Future<void> completeReviewPractice() async {
    await applyHeartRecovery(shouldNotify: false);
    final nextHearts = min(AppConstants.maxHearts, progress.hearts + 1);
    progress = progress.copyWith(
      hearts: nextHearts,
      totalXp: progress.totalXp + 3,
      todayXp: progress.todayXp + 3,
      clearHeartRecoveryStartedAt: nextHearts == AppConstants.maxHearts,
      heartRecoveryStartedAt: nextHearts < AppConstants.maxHearts
          ? progress.heartRecoveryStartedAt ?? DateTime.now().toIso8601String()
          : null,
    );
    await _repository.saveProgress(progress);
    notifyListeners();
  }

  Future<void> applyHeartRecovery({bool shouldNotify = true}) async {
    if (progress.hearts >= AppConstants.maxHearts) {
      if (progress.heartRecoveryStartedAt != null) {
        progress = progress.copyWith(clearHeartRecoveryStartedAt: true);
        await _repository.saveProgress(progress);
      }
      if (shouldNotify) {
        notifyListeners();
      }
      return;
    }

    final startedAt = progress.heartRecoveryStartedAt;
    if (startedAt == null) {
      progress = progress.copyWith(
        heartRecoveryStartedAt: DateTime.now().toIso8601String(),
      );
      await _repository.saveProgress(progress);
      if (shouldNotify) {
        notifyListeners();
      }
      return;
    }

    final started = DateTime.tryParse(startedAt);
    if (started == null) {
      progress = progress.copyWith(
        heartRecoveryStartedAt: DateTime.now().toIso8601String(),
      );
      await _repository.saveProgress(progress);
      if (shouldNotify) {
        notifyListeners();
      }
      return;
    }

    // Recover one heart per interval while preserving leftover timer progress.
    final now = DateTime.now();
    final interval = const Duration(minutes: AppConstants.heartRecoveryMinutes);
    final elapsedIntervals =
        now.difference(started).inMinutes ~/ interval.inMinutes;
    if (elapsedIntervals <= 0) {
      if (shouldNotify) {
        notifyListeners();
      }
      return;
    }

    final recoveredHearts = min(
      AppConstants.maxHearts,
      progress.hearts + elapsedIntervals,
    );
    progress = progress.copyWith(
      hearts: recoveredHearts,
      clearHeartRecoveryStartedAt: recoveredHearts == AppConstants.maxHearts,
      heartRecoveryStartedAt: recoveredHearts < AppConstants.maxHearts
          ? started.add(interval * elapsedIntervals).toIso8601String()
          : null,
    );
    await _repository.saveProgress(progress);
    if (shouldNotify) {
      notifyListeners();
    }
  }

  List<Achievement> achievements() {
    final completedLessons = progress.completedLessonIds.length;
    final completedLevels = ProgressCalculator.completedLevelCount(
      levels: _repository.learningRepository.levels,
      completedLessonIds: progress.completedLessonIds,
    );

    return [
      Achievement(
        id: 'first_step',
        title: 'Первый шаг',
        description: 'Пройди первый урок.',
        icon: Icons.rocket_launch,
        isUnlocked: completedLessons >= 1,
        progress: (completedLessons / 1).clamp(0, 1).toDouble(),
      ),
      Achievement(
        id: 'streak_3',
        title: 'Искра 3 дней',
        description: 'Учись три дня подряд.',
        icon: Icons.local_fire_department,
        isUnlocked: progress.streak >= 3,
        progress: (progress.streak / 3).clamp(0, 1).toDouble(),
      ),
      Achievement(
        id: 'xp_500',
        title: 'Коллекционер опыта',
        description: 'Набери 500 опыта.',
        icon: Icons.bolt,
        isUnlocked: progress.totalXp >= 500,
        progress: (progress.totalXp / 500).clamp(0, 1).toDouble(),
      ),
      Achievement(
        id: 'level_finish',
        title: 'Уровень закрыт',
        description: 'Пройди все уроки одного уровня.',
        icon: Icons.workspace_premium,
        isUnlocked: completedLevels >= 1,
        progress: (completedLevels / 1).clamp(0, 1).toDouble(),
      ),
      Achievement(
        id: 'dictionary_fan',
        title: 'Коллекционер слов',
        description: 'Сохрани 10 слов.',
        icon: Icons.menu_book,
        isUnlocked: progress.favoriteWordIds.length >= 10,
        progress: (progress.favoriteWordIds.length / 10).clamp(0, 1).toDouble(),
      ),
    ];
  }

  String _dateKey(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    return day.toIso8601String();
  }
}
