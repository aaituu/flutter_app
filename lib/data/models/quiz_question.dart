enum QuestionType {
  multipleChoice,
  translation,
  listening,
  listeningTranslation,
  listeningMeaning,
  listeningFillBlank,
  listeningWordOrder,
  matching,
  fillBlank,
  wordOrder,
}

extension QuestionTypeInfo on QuestionType {
  bool get isListening {
    return switch (this) {
      QuestionType.listening ||
      QuestionType.listeningTranslation ||
      QuestionType.listeningMeaning ||
      QuestionType.listeningFillBlank ||
      QuestionType.listeningWordOrder =>
        true,
      _ => false,
    };
  }

  bool get usesWordTiles {
    return this == QuestionType.wordOrder ||
        this == QuestionType.listeningTranslation ||
        this == QuestionType.listeningWordOrder;
  }
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.type,
    required this.prompt,
    required this.options,
    required this.answer,
    required this.topic,
    this.helper,
    this.audioText,
    this.fallbackCue,
    this.explanation,
  });

  final String id;
  final QuestionType type;
  final String prompt;
  final List<String> options;
  final String answer;
  final String topic;
  final String? helper;
  final String? audioText;
  final String? fallbackCue;
  final String? explanation;

  bool isCorrect(String value) {
    return _normalize(value) == _normalize(answer);
  }

  String _normalize(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), '')
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .join(' ');
  }

  bool get isListening {
    return type.isListening;
  }

  bool get usesWordTiles {
    return type.usesWordTiles;
  }

  String get label {
    switch (type) {
      case QuestionType.multipleChoice:
        return 'Выбор ответа';
      case QuestionType.translation:
        return 'Перевод';
      case QuestionType.listening:
        return 'Аудирование';
      case QuestionType.listeningTranslation:
        return 'Аудио-перевод';
      case QuestionType.listeningMeaning:
        return 'Смысл на слух';
      case QuestionType.listeningFillBlank:
        return 'Пропуск на слух';
      case QuestionType.listeningWordOrder:
        return 'Порядок слов на слух';
      case QuestionType.matching:
        return 'Соответствие';
      case QuestionType.fillBlank:
        return 'Заполни пропуск';
      case QuestionType.wordOrder:
        return 'Порядок слов';
    }
  }
}
