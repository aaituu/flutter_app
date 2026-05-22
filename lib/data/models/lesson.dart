import 'quiz_question.dart';
import 'vocabulary_word.dart';

enum LessonKind {
  vocabulary,
  grammar,
  listening,
  translation,
  multipleChoice,
  matching,
  fillBlank,
}

class Lesson {
  const Lesson({
    required this.id,
    required this.levelId,
    required this.unitId,
    required this.title,
    required this.description,
    required this.topicTitle,
    required this.kind,
    required this.xp,
    required this.grammarTopic,
    required this.theory,
    required this.rules,
    required this.examples,
    required this.vocabulary,
    required this.questions,
  });

  final String id;
  final String levelId;
  final String unitId;
  final String title;
  final String description;
  final String topicTitle;
  final LessonKind kind;
  final int xp;
  final String grammarTopic;
  final String theory;
  final List<String> rules;
  final List<String> examples;
  final List<VocabularyWord> vocabulary;
  final List<QuizQuestion> questions;

  String get kindLabel {
    switch (kind) {
      case LessonKind.vocabulary:
        return 'Слова';
      case LessonKind.grammar:
        return 'Грамматика';
      case LessonKind.listening:
        return 'Аудирование';
      case LessonKind.translation:
        return 'Перевод';
      case LessonKind.multipleChoice:
        return 'Выбор';
      case LessonKind.matching:
        return 'Соответствие';
      case LessonKind.fillBlank:
        return 'Пропуск';
    }
  }
}
