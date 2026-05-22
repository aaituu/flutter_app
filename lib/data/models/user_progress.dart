import '../../core/constants/app_constants.dart';

class UserProgress {
  const UserProgress({
    required this.selectedLevel,
    required this.completedLessonIds,
    required this.favoriteWordIds,
    required this.difficultWordIds,
    required this.weakTopicMistakes,
    required this.totalXp,
    required this.todayXp,
    required this.hearts,
    required this.gems,
    required this.streak,
    required this.dailyGoal,
    required this.quizCorrectAnswers,
    required this.quizTotalAnswers,
    required this.useDarkTheme,
    required this.practiceRemindersEnabled,
    required this.soundEffectsEnabled,
    this.lastStudyDate,
    this.heartRecoveryStartedAt,
  });

  factory UserProgress.initial({String selectedLevel = 'A1'}) {
    return UserProgress(
      selectedLevel: selectedLevel,
      completedLessonIds: const {},
      favoriteWordIds: const {},
      difficultWordIds: const {},
      weakTopicMistakes: const {},
      totalXp: 0,
      todayXp: 0,
      hearts: AppConstants.maxHearts,
      gems: AppConstants.startingGems,
      streak: 0,
      dailyGoal: AppConstants.defaultDailyGoal,
      quizCorrectAnswers: 0,
      quizTotalAnswers: 0,
      useDarkTheme: false,
      practiceRemindersEnabled: true,
      soundEffectsEnabled: true,
    );
  }

  final String selectedLevel;
  final Set<String> completedLessonIds;
  final Set<String> favoriteWordIds;
  final Set<String> difficultWordIds;
  final Map<String, int> weakTopicMistakes;
  final int totalXp;
  final int todayXp;
  final int hearts;
  final int gems;
  final int streak;
  final int dailyGoal;
  final int quizCorrectAnswers;
  final int quizTotalAnswers;
  final bool useDarkTheme;
  final bool practiceRemindersEnabled;
  final bool soundEffectsEnabled;
  final String? lastStudyDate;
  final String? heartRecoveryStartedAt;

  UserProgress copyWith({
    String? selectedLevel,
    Set<String>? completedLessonIds,
    Set<String>? favoriteWordIds,
    Set<String>? difficultWordIds,
    Map<String, int>? weakTopicMistakes,
    int? totalXp,
    int? todayXp,
    int? hearts,
    int? gems,
    int? streak,
    int? dailyGoal,
    int? quizCorrectAnswers,
    int? quizTotalAnswers,
    bool? useDarkTheme,
    bool? practiceRemindersEnabled,
    bool? soundEffectsEnabled,
    String? lastStudyDate,
    String? heartRecoveryStartedAt,
    bool clearHeartRecoveryStartedAt = false,
  }) {
    return UserProgress(
      selectedLevel: selectedLevel ?? this.selectedLevel,
      completedLessonIds: completedLessonIds ?? this.completedLessonIds,
      favoriteWordIds: favoriteWordIds ?? this.favoriteWordIds,
      difficultWordIds: difficultWordIds ?? this.difficultWordIds,
      weakTopicMistakes: weakTopicMistakes ?? this.weakTopicMistakes,
      totalXp: totalXp ?? this.totalXp,
      todayXp: todayXp ?? this.todayXp,
      hearts: hearts ?? this.hearts,
      gems: gems ?? this.gems,
      streak: streak ?? this.streak,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      quizCorrectAnswers: quizCorrectAnswers ?? this.quizCorrectAnswers,
      quizTotalAnswers: quizTotalAnswers ?? this.quizTotalAnswers,
      useDarkTheme: useDarkTheme ?? this.useDarkTheme,
      practiceRemindersEnabled:
          practiceRemindersEnabled ?? this.practiceRemindersEnabled,
      soundEffectsEnabled: soundEffectsEnabled ?? this.soundEffectsEnabled,
      lastStudyDate: lastStudyDate ?? this.lastStudyDate,
      heartRecoveryStartedAt: clearHeartRecoveryStartedAt
          ? null
          : heartRecoveryStartedAt ?? this.heartRecoveryStartedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'selectedLevel': selectedLevel,
      'completedLessonIds': completedLessonIds.toList(),
      'favoriteWordIds': favoriteWordIds.toList(),
      'difficultWordIds': difficultWordIds.toList(),
      'weakTopicMistakes': weakTopicMistakes,
      'totalXp': totalXp,
      'todayXp': todayXp,
      'hearts': hearts,
      'gems': gems,
      'streak': streak,
      'dailyGoal': dailyGoal,
      'quizCorrectAnswers': quizCorrectAnswers,
      'quizTotalAnswers': quizTotalAnswers,
      'useDarkTheme': useDarkTheme,
      'practiceRemindersEnabled': practiceRemindersEnabled,
      'soundEffectsEnabled': soundEffectsEnabled,
      'lastStudyDate': lastStudyDate,
      'heartRecoveryStartedAt': heartRecoveryStartedAt,
    };
  }

  factory UserProgress.fromJson(Map<String, dynamic> json) {
    final weakTopics =
        (json['weakTopicMistakes'] as Map<String, dynamic>? ?? {})
            .map((key, value) => MapEntry(key, value as int));

    return UserProgress(
      selectedLevel: json['selectedLevel'] as String? ?? 'A1',
      completedLessonIds: Set<String>.from(
        json['completedLessonIds'] as List? ?? const [],
      ),
      favoriteWordIds: Set<String>.from(
        json['favoriteWordIds'] as List? ?? const [],
      ),
      difficultWordIds: Set<String>.from(
        json['difficultWordIds'] as List? ?? const [],
      ),
      weakTopicMistakes: weakTopics,
      totalXp: json['totalXp'] as int? ?? 0,
      todayXp: json['todayXp'] as int? ?? 0,
      hearts: json['hearts'] as int? ?? AppConstants.maxHearts,
      gems: json['gems'] as int? ?? AppConstants.startingGems,
      streak: json['streak'] as int? ?? 0,
      dailyGoal: json['dailyGoal'] as int? ?? AppConstants.defaultDailyGoal,
      quizCorrectAnswers: json['quizCorrectAnswers'] as int? ?? 0,
      quizTotalAnswers: json['quizTotalAnswers'] as int? ?? 0,
      useDarkTheme: json['useDarkTheme'] as bool? ?? false,
      practiceRemindersEnabled:
          json['practiceRemindersEnabled'] as bool? ?? true,
      soundEffectsEnabled: json['soundEffectsEnabled'] as bool? ?? true,
      lastStudyDate: json['lastStudyDate'] as String?,
      heartRecoveryStartedAt: json['heartRecoveryStartedAt'] as String?,
    );
  }
}
