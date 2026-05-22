import 'dart:math';

import '../../core/constants/app_constants.dart';
import '../models/learning_level.dart';
import '../models/lesson.dart';
import '../models/quiz_question.dart';
import '../models/vocabulary_word.dart';

class LearningRepository {
  LearningRepository() {
    _topicsByLevel = _buildTopics();
    _vocabulary = _buildVocabulary();
    _levels = _buildLevels();
  }

  late final Map<String, List<_TopicSeed>> _topicsByLevel;
  late final List<VocabularyWord> _vocabulary;
  late final List<LearningLevel> _levels;

  List<LearningLevel> get levels => _levels;
  List<VocabularyWord> get vocabulary => _vocabulary;

  LearningLevel levelById(String id) {
    return _levels.firstWhere(
      (level) => level.id == id,
      orElse: () => _levels.first,
    );
  }

  Lesson? lessonById(String lessonId) {
    for (final level in _levels) {
      for (final lesson in level.lessons) {
        if (lesson.id == lessonId) {
          return lesson;
        }
      }
    }
    return null;
  }

  List<String> orderedLessonIdsForLevel(String levelId) {
    return levelById(levelId).lessons.map((lesson) => lesson.id).toList();
  }

  List<VocabularyWord> wordsByLevel(String levelId) {
    return _vocabulary.where((word) => word.level == levelId).toList();
  }

  VocabularyWord? wordById(String id) {
    for (final word in _vocabulary) {
      if (word.id == id) {
        return word;
      }
    }
    return null;
  }

  List<LearningLevel> _buildLevels() {
    final descriptions = {
      'A1': 'Первые слова, простые вопросы и короткие фразы.',
      'A2': 'Путешествия, покупки, здоровье и повседневные темы.',
      'B1': 'Работа, технологии, культура и уверенное общение.',
      'B2': 'Общество, медиа, бизнес и аргументация.',
      'C1': 'Академический английский, политика и формальное письмо.',
      'C2': 'Идиомы, дебаты, абстрактные идеи и профессиональная речь.',
    };
    final colors = [
      0xFF22B573,
      0xFF2F80ED,
      0xFFFFB703,
      0xFFFF7A59,
      0xFF8E6BE8,
      0xFF00A6A6
    ];

    return List.generate(AppConstants.levels.length, (levelIndex) {
      final levelId = AppConstants.levels[levelIndex];
      final topics = _topicsByLevel[levelId]!;
      final units = List.generate(3, (unitIndex) {
        final unitTopics = topics.skip(unitIndex * 2).take(2).toList();
        final unitId = '$levelId-u${unitIndex + 1}';
        final lessons = List.generate(5, (lessonIndex) {
          final topic = unitTopics[lessonIndex % unitTopics.length];
          final lessonId = '$unitId-l${lessonIndex + 1}';
          final kind =
              _lessonKinds[(unitIndex * 5 + lessonIndex) % _lessonKinds.length];
          final words = _selectWords(levelId, topic, lessonIndex);
          return Lesson(
            id: lessonId,
            levelId: levelId,
            unitId: unitId,
            title: 'Урок ${lessonIndex + 1}: ${topic.titleRu}',
            description: 'Тема урока: ${topic.titleRu.toLowerCase()}',
            topicTitle: topic.titleRu,
            kind: kind,
            xp: AppConstants.baseLessonXp + levelIndex * 4 + lessonIndex,
            grammarTopic: topic.grammarRu,
            theory: _theory(levelId, topic),
            rules: _rules(topic),
            examples: _examples(topic, words.take(3).toList()),
            vocabulary: words,
            questions:
                _buildQuestions(lessonId, topic, words, wordsByLevel(levelId)),
          );
        });

        return LearningUnit(
          id: unitId,
          title: 'Раздел ${unitIndex + 1}',
          description: unitTopics.map((topic) => topic.titleRu).join(' + '),
          lessons: lessons,
        );
      });

      return LearningLevel(
        id: levelId,
        title: '$levelId English',
        description: descriptions[levelId]!,
        units: units,
        colorValue: colors[levelIndex],
      );
    });
  }

  List<VocabularyWord> _buildVocabulary() {
    final words = <VocabularyWord>[];
    for (final entry in _topicsByLevel.entries) {
      for (final topic in entry.value) {
        for (var i = 0; i < topic.words.length; i++) {
          final pair = topic.words[i];
          final example = _examplePair(entry.key, topic, pair);
          words.add(
            VocabularyWord(
              id: '${entry.key}_${topic.id}_$i',
              english: pair.english,
              transcription: _transcription(pair.english),
              translation: pair.russian,
              example: '${example.$1} — ${example.$2}',
              level: entry.key,
              topic: topic.titleRu,
              difficulty: _difficultyFor(entry.key),
            ),
          );
        }
      }
    }
    return words;
  }

  List<VocabularyWord> _selectWords(
      String levelId, _TopicSeed topic, int lessonIndex) {
    final topicWords = _vocabulary
        .where((word) => word.level == levelId && word.topic == topic.titleRu)
        .toList();
    final start = (lessonIndex * 3) % topicWords.length;
    return List.generate(
        6, (index) => topicWords[(start + index) % topicWords.length]);
  }

  List<QuizQuestion> _buildQuestions(
    String lessonId,
    _TopicSeed topic,
    List<VocabularyWord> words,
    List<VocabularyWord> levelWords,
  ) {
    final random = Random(lessonId.hashCode);
    final types = [
      QuestionType.multipleChoice,
      QuestionType.translation,
      QuestionType.listening,
      QuestionType.listeningTranslation,
      QuestionType.listeningMeaning,
      QuestionType.listeningFillBlank,
      QuestionType.listeningWordOrder,
      QuestionType.matching,
      QuestionType.fillBlank,
      QuestionType.wordOrder,
    ];

    return List.generate(types.length, (index) {
      final type = types[index];
      final word = words[index % words.length];
      final englishSentence = _exampleEnglish(word);
      final russianSentence = _exampleRussian(word);
      final answer = switch (type) {
        QuestionType.multipleChoice => word.translation,
        QuestionType.translation => word.english,
        QuestionType.listening => word.translation,
        QuestionType.listeningTranslation => russianSentence,
        QuestionType.listeningMeaning => russianSentence,
        QuestionType.listeningFillBlank => word.english,
        QuestionType.listeningWordOrder => englishSentence,
        QuestionType.matching => word.translation,
        QuestionType.fillBlank => word.english,
        QuestionType.wordOrder => englishSentence,
      };

      final options = switch (type) {
        QuestionType.listeningTranslation =>
          _tilesFor(russianSentence, ['я', 'мы', 'сегодня']..shuffle(random)),
        QuestionType.listeningWordOrder =>
          _tilesFor(englishSentence, ['today', 'can', 'the']..shuffle(random)),
        QuestionType.wordOrder =>
          _tilesFor(englishSentence, ['we', 'often', 'clear']..shuffle(random)),
        QuestionType.listening ||
        QuestionType.multipleChoice ||
        QuestionType.matching ||
        QuestionType.listeningMeaning =>
          _optionsFor(
              answer: answer,
              word: word,
              levelWords: levelWords,
              useEnglish: false,
              random: random),
        QuestionType.translation ||
        QuestionType.listeningFillBlank ||
        QuestionType.fillBlank =>
          _optionsFor(
              answer: answer,
              word: word,
              levelWords: levelWords,
              useEnglish: true,
              random: random),
      };

      return QuizQuestion(
        id: '$lessonId-q${index + 1}',
        type: type,
        prompt: _promptFor(type, word, topic),
        options: options,
        answer: answer,
        topic: topic.titleRu,
        helper: type.isListening ? null : word.example,
        audioText: type.isListening
            ? (type == QuestionType.listening ? word.english : englishSentence)
            : null,
        fallbackCue: type.isListening ? 'Тема: ${topic.titleRu}' : null,
        explanation:
            _explanationFor(type, word, englishSentence, russianSentence),
      );
    });
  }

  List<String> _tilesFor(String sentence, List<String> extras) {
    final tiles = sentence
        .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), '')
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    return [...tiles, ...extras.take(1)]..shuffle(Random(sentence.hashCode));
  }

  List<String> _optionsFor({
    required String answer,
    required VocabularyWord word,
    required List<VocabularyWord> levelWords,
    required bool useEnglish,
    required Random random,
  }) {
    final wrong = levelWords
        .where((candidate) => candidate.id != word.id)
        .map((candidate) =>
            useEnglish ? candidate.english : candidate.translation)
        .toSet()
        .toList()
      ..shuffle(random);
    return ([answer, ...wrong.take(3)]..shuffle(random)).toList();
  }

  String _promptFor(QuestionType type, VocabularyWord word, _TopicSeed topic) {
    return switch (type) {
      QuestionType.multipleChoice => 'Выбери перевод слова "${word.english}".',
      QuestionType.translation =>
        'Переведи на английский: ${word.translation}.',
      QuestionType.listening => 'Прослушай слово и выбери русский перевод.',
      QuestionType.listeningTranslation =>
        'Прослушай предложение и собери русский перевод.',
      QuestionType.listeningMeaning =>
        'Прослушай предложение и выбери правильный смысл.',
      QuestionType.listeningFillBlank =>
        'Прослушай предложение и выбери пропущенное слово.',
      QuestionType.listeningWordOrder =>
        'Прослушай предложение и собери английскую фразу.',
      QuestionType.matching => 'Подбери значение для "${word.english}".',
      QuestionType.fillBlank =>
        'Заполни пропуск: ${_exampleEnglish(word).replaceFirst(word.english, '_____')}',
      QuestionType.wordOrder =>
        'Собери английское предложение по теме "${topic.titleRu}".',
    };
  }

  String _explanationFor(
    QuestionType type,
    VocabularyWord word,
    String englishSentence,
    String russianSentence,
  ) {
    return switch (type) {
      QuestionType.multipleChoice =>
        '"${word.english}" значит "${word.translation}".',
      QuestionType.translation =>
        'Правильный английский вариант: ${word.english}.',
      QuestionType.listening => 'Ты услышал слово "${word.english}".',
      QuestionType.listeningTranslation =>
        'Перевод предложения: $russianSentence.',
      QuestionType.listeningMeaning => 'Смысл предложения: $russianSentence.',
      QuestionType.listeningFillBlank => 'Пропущенное слово: ${word.english}.',
      QuestionType.listeningWordOrder => 'Правильный порядок: $englishSentence',
      QuestionType.matching =>
        '"${word.english}" соответствует "${word.translation}".',
      QuestionType.fillBlank =>
        'В пропуске должно быть слово "${word.english}".',
      QuestionType.wordOrder => 'Правильный порядок: $englishSentence',
    };
  }

  String _theory(String levelId, _TopicSeed topic) {
    return 'В этом уроке ты изучаешь тему "${topic.titleRu}" и тренируешь ${topic.grammarRu}. Сначала запомни слова, затем попробуй услышать и собрать фразы без подсказок.';
  }

  List<String> _rules(_TopicSeed topic) {
    return [
      'Сначала найди главное слово в предложении.',
      'Для темы "${topic.titleRu}" запоминай слово вместе с примером.',
      'В английском обычно порядок такой: кто/что + действие + детали.',
    ];
  }

  List<String> _examples(_TopicSeed topic, List<VocabularyWord> words) {
    return [
      for (final word in words) '${word.english}: ${word.translation}',
      'Тема: ${topic.titleEn} — ${topic.titleRu}',
    ];
  }

  (String, String) _examplePair(
    String levelId,
    _TopicSeed topic,
    _WordPair pair,
  ) {
    final key = '$levelId:${topic.id}:${pair.english}';
    final exact = _exactExamples[key];
    if (exact != null) {
      return exact;
    }
    return switch (topic.id) {
      'travel' => (
          'I need a ${pair.english} for my trip.',
          'мне нужен ${pair.russian} для поездки.'
        ),
      'health' => (
          'The ${pair.english} is important for health.',
          '${pair.russian} важен для здоровья.'
        ),
      'shopping' => (
          'The ${pair.english} is clear on the receipt.',
          '${pair.russian} понятен в чеке.'
        ),
      'directions' => (
          'Turn ${pair.english} near the station.',
          'поверни ${pair.russian} возле станции.'
        ),
      'weather' => (
          'The weather is ${pair.english} today.',
          'сегодня погода: ${pair.russian}.'
        ),
      'hobbies' => (
          'I enjoy ${pair.english} at the weekend.',
          'на выходных мне нравится ${pair.russian}.'
        ),
      _ => (
          'This topic includes ${pair.english}.',
          'эта тема включает ${pair.russian}.'
        ),
    };
  }

  String _exampleEnglish(VocabularyWord word) {
    return word.example.split(' — ').first;
  }

  String _exampleRussian(VocabularyWord word) {
    final parts = word.example.split(' — ');
    return parts.length > 1 ? parts.sublist(1).join(' — ') : word.translation;
  }

  String _transcription(String word) {
    return _transcriptions[word] ?? '/${word.replaceAll('-', ' ')}/';
  }

  String _difficultyFor(String level) {
    return switch (level) {
      'A1' || 'A2' => 'База',
      'B1' || 'B2' => 'Рост',
      _ => 'Продвинутый',
    };
  }

  Map<String, List<_TopicSeed>> _buildTopics() {
    return {
      'A1': [
        _topic('greetings', 'Greetings', 'Приветствия', 'глагол to be', [
          ('hello', 'привет'),
          ('goodbye', 'до свидания'),
          ('please', 'пожалуйста'),
          ('thanks', 'спасибо'),
          ('sorry', 'извини'),
          ('name', 'имя'),
          ('welcome', 'добро пожаловать'),
          ('friend', 'друг'),
        ]),
        _topic('family', 'Family', 'Семья', 'притяжательные местоимения', [
          ('mother', 'мама'),
          ('father', 'папа'),
          ('sister', 'сестра'),
          ('brother', 'брат'),
          ('child', 'ребёнок'),
          ('parents', 'родители'),
          ('home', 'дом'),
          ('love', 'любовь'),
        ]),
        _topic('numbers', 'Numbers', 'Числа', 'множественное число', [
          ('one', 'один'),
          ('two', 'два'),
          ('three', 'три'),
          ('ten', 'десять'),
          ('hundred', 'сто'),
          ('first', 'первый'),
          ('last', 'последний'),
          ('number', 'число'),
        ]),
        _topic('food', 'Food', 'Еда', 'артикли a/an', [
          ('bread', 'хлеб'),
          ('water', 'вода'),
          ('apple', 'яблоко'),
          ('milk', 'молоко'),
          ('rice', 'рис'),
          ('tea', 'чай'),
          ('breakfast', 'завтрак'),
          ('hungry', 'голодный'),
        ]),
        _topic('school', 'School', 'Школа', 'простые вопросы', [
          ('school', 'школа'),
          ('teacher', 'учитель'),
          ('student', 'ученик'),
          ('book', 'книга'),
          ('lesson', 'урок'),
          ('pen', 'ручка'),
          ('desk', 'парта'),
          ('answer', 'ответ'),
        ]),
        _topic('routine', 'Daily routine', 'Распорядок дня', 'Present Simple', [
          ('wake', 'просыпаться'),
          ('sleep', 'спать'),
          ('work', 'работать'),
          ('study', 'учиться'),
          ('walk', 'гулять'),
          ('clean', 'убирать'),
          ('cook', 'готовить'),
          ('evening', 'вечер'),
        ]),
      ],
      'A2': [
        _topic('travel', 'Travel', 'Путешествия', 'Past Simple', [
          ('ticket', 'билет'),
          ('station', 'станция'),
          ('airport', 'аэропорт'),
          ('hotel', 'отель'),
          ('luggage', 'багаж'),
          ('passport', 'паспорт'),
          ('map', 'карта'),
          ('journey', 'поездка'),
        ]),
        _topic('health', 'Health', 'Здоровье', 'should/should not', [
          ('doctor', 'врач'),
          ('medicine', 'лекарство'),
          ('pain', 'боль'),
          ('fever', 'температура'),
          ('healthy', 'здоровый'),
          ('tired', 'уставший'),
          ('rest', 'отдых'),
          ('exercise', 'упражнение'),
        ]),
        _topic('shopping', 'Shopping', 'Покупки', 'countable nouns', [
          ('price', 'цена'),
          ('cash', 'наличные'),
          ('card', 'карта'),
          ('receipt', 'чек'),
          ('cheap', 'дешёвый'),
          ('expensive', 'дорогой'),
          ('size', 'размер'),
          ('shop', 'магазин'),
        ]),
        _topic('directions', 'Directions', 'Направления', 'предлоги места', [
          ('left', 'налево'),
          ('right', 'направо'),
          ('straight', 'прямо'),
          ('corner', 'угол'),
          ('bridge', 'мост'),
          ('street', 'улица'),
          ('near', 'рядом'),
          ('behind', 'позади'),
        ]),
        _topic('weather', 'Weather', 'Погода', 'future plans', [
          ('sunny', 'солнечно'),
          ('rainy', 'дождливо'),
          ('windy', 'ветрено'),
          ('cloudy', 'облачно'),
          ('warm', 'тёплый'),
          ('cold', 'холодный'),
          ('forecast', 'прогноз'),
          ('season', 'сезон'),
        ]),
        _topic('hobbies', 'Hobbies', 'Хобби', 'like/enjoy + ing', [
          ('music', 'музыка'),
          ('dance', 'танец'),
          ('painting', 'рисование'),
          ('cycling', 'велоспорт'),
          ('reading', 'чтение'),
          ('game', 'игра'),
          ('photo', 'фото'),
          ('weekend', 'выходные'),
        ]),
      ],
      'B1': [
        _topic('work', 'Work', 'Работа', 'modal verbs', [
          ('manager', 'менеджер'),
          ('deadline', 'срок'),
          ('meeting', 'встреча'),
          ('salary', 'зарплата'),
          ('project', 'проект'),
          ('task', 'задача'),
          ('team', 'команда'),
          ('skill', 'навык'),
        ]),
        _topic('environment', 'Environment', 'Экология', 'cause and result', [
          ('pollution', 'загрязнение'),
          ('climate', 'климат'),
          ('recycle', 'перерабатывать'),
          ('waste', 'отходы'),
          ('forest', 'лес'),
          ('energy', 'энергия'),
          ('protect', 'защищать'),
          ('nature', 'природа'),
        ]),
        _topic('technology', 'Technology', 'Технологии', 'present perfect', [
          ('device', 'устройство'),
          ('software', 'программа'),
          ('network', 'сеть'),
          ('screen', 'экран'),
          ('update', 'обновление'),
          ('privacy', 'приватность'),
          ('password', 'пароль'),
          ('message', 'сообщение'),
        ]),
        _topic('culture', 'Culture', 'Культура', 'reported speech', [
          ('tradition', 'традиция'),
          ('festival', 'фестиваль'),
          ('custom', 'обычай'),
          ('art', 'искусство'),
          ('museum', 'музей'),
          ('language', 'язык'),
          ('history', 'история'),
          ('identity', 'идентичность'),
        ]),
        _topic('education', 'Education', 'Образование', 'conditionals', [
          ('degree', 'диплом'),
          ('course', 'курс'),
          ('exam', 'экзамен'),
          ('research', 'исследование'),
          ('lecture', 'лекция'),
          ('grade', 'оценка'),
          ('knowledge', 'знание'),
          ('subject', 'предмет'),
        ]),
        _topic('communication', 'Communication', 'Общение', 'linking words', [
          ('opinion', 'мнение'),
          ('advice', 'совет'),
          ('promise', 'обещание'),
          ('argue', 'спорить'),
          ('explain', 'объяснять'),
          ('reply', 'отвечать'),
          ('request', 'просьба'),
          ('support', 'поддержка'),
        ]),
      ],
      'B2': [
        _topic('society', 'Society', 'Общество', 'passive voice', [
          ('citizen', 'гражданин'),
          ('rights', 'права'),
          ('community', 'сообщество'),
          ('policy', 'политика'),
          ('equality', 'равенство'),
          ('poverty', 'бедность'),
          ('service', 'услуга'),
          ('justice', 'справедливость'),
        ]),
        _topic('media', 'Media', 'Медиа', 'relative clauses', [
          ('headline', 'заголовок'),
          ('source', 'источник'),
          ('broadcast', 'трансляция'),
          ('audience', 'аудитория'),
          ('article', 'статья'),
          ('bias', 'предвзятость'),
          ('evidence', 'доказательство'),
          ('report', 'отчёт'),
        ]),
        _topic('business', 'Business', 'Бизнес', 'formal requests', [
          ('contract', 'контракт'),
          ('profit', 'прибыль'),
          ('client', 'клиент'),
          ('market', 'рынок'),
          ('budget', 'бюджет'),
          ('brand', 'бренд'),
          ('strategy', 'стратегия'),
          ('negotiate', 'вести переговоры'),
        ]),
        _topic('science', 'Science', 'Наука', 'cause and effect', [
          ('experiment', 'эксперимент'),
          ('theory', 'теория'),
          ('data', 'данные'),
          ('method', 'метод'),
          ('discovery', 'открытие'),
          ('sample', 'образец'),
          ('measure', 'измерять'),
          ('result', 'результат'),
        ]),
        _topic(
            'relationships', 'Relationships', 'Отношения', 'contrast clauses', [
          ('trust', 'доверие'),
          ('respect', 'уважение'),
          ('conflict', 'конфликт'),
          ('supportive', 'поддерживающий'),
          ('honest', 'честный'),
          ('boundary', 'граница'),
          ('partner', 'партнёр'),
          ('empathy', 'эмпатия'),
        ]),
        _topic('opinions', 'Opinions', 'Мнения', 'argument structure', [
          ('claim', 'утверждение'),
          ('reason', 'причина'),
          ('persuade', 'убеждать'),
          ('doubt', 'сомнение'),
          ('agree', 'соглашаться'),
          ('disagree', 'не соглашаться'),
          ('point', 'точка зрения'),
          ('conclusion', 'вывод'),
        ]),
      ],
      'C1': [
        _topic('academic', 'Academic English', 'Академический английский',
            'hedging', [
          ('hypothesis', 'гипотеза'),
          ('framework', 'рамка'),
          ('citation', 'цитата'),
          ('validity', 'достоверность'),
          ('analysis', 'анализ'),
          ('interpret', 'интерпретировать'),
          ('assumption', 'предположение'),
          ('criterion', 'критерий'),
        ]),
        _topic('politics', 'Politics', 'Политика', 'inversion', [
          ('election', 'выборы'),
          ('parliament', 'парламент'),
          ('campaign', 'кампания'),
          ('reform', 'реформа'),
          ('minister', 'министр'),
          ('debate', 'дебаты'),
          ('authority', 'власть'),
          ('vote', 'голосовать'),
        ]),
        _topic('economics', 'Economics', 'Экономика', 'nominalization', [
          ('inflation', 'инфляция'),
          ('investment', 'инвестиция'),
          ('revenue', 'выручка'),
          ('demand', 'спрос'),
          ('supply', 'предложение'),
          ('currency', 'валюта'),
          ('forecast', 'прогноз'),
          ('growth', 'рост'),
        ]),
        _topic('psychology', 'Psychology', 'Психология', 'advanced clauses', [
          ('behavior', 'поведение'),
          ('memory', 'память'),
          ('motivation', 'мотивация'),
          ('perception', 'восприятие'),
          ('emotion', 'эмоция'),
          ('habit', 'привычка'),
          ('therapy', 'терапия'),
          ('resilience', 'устойчивость'),
        ]),
        _topic(
            'literature', 'Literature', 'Литература', 'figurative language', [
          ('novel', 'роман'),
          ('plot', 'сюжет'),
          ('character', 'персонаж'),
          ('symbol', 'символ'),
          ('theme', 'тема'),
          ('narrator', 'рассказчик'),
          ('metaphor', 'метафора'),
          ('tone', 'тон'),
        ]),
        _topic('formal-writing', 'Formal writing', 'Формальное письмо',
            'cohesion', [
          ('therefore', 'следовательно'),
          ('moreover', 'более того'),
          ('nevertheless', 'тем не менее'),
          ('proposal', 'предложение'),
          ('summary', 'краткое изложение'),
          ('draft', 'черновик'),
          ('revise', 'редактировать'),
          ('clarify', 'прояснять'),
        ]),
      ],
      'C2': [
        _topic('idioms', 'Advanced idioms', 'Продвинутые идиомы',
            'idiomatic nuance', [
          ('breakthrough', 'прорыв'),
          ('setback', 'неудача'),
          ('insight', 'озарение'),
          ('leverage', 'использовать преимущество'),
          ('trade-off', 'компромисс'),
          ('drawback', 'недостаток'),
          ('upshot', 'итог'),
          ('stance', 'позиция'),
        ]),
        _topic('debate', 'Debate', 'Дебаты', 'rhetorical emphasis', [
          ('rebuttal', 'опровержение'),
          ('premise', 'посылка'),
          ('fallacy', 'ошибка рассуждения'),
          ('counterpoint', 'контраргумент'),
          ('consensus', 'консенсус'),
          ('assert', 'утверждать'),
          ('challenge', 'оспаривать'),
          ('concede', 'уступать'),
        ]),
        _topic('abstract', 'Abstract ideas', 'Абстрактные идеи',
            'precision editing', [
          ('ambiguity', 'двусмысленность'),
          ('paradox', 'парадокс'),
          ('essence', 'сущность'),
          ('phenomenon', 'явление'),
          ('integrity', 'целостность'),
          ('complexity', 'сложность'),
          ('continuity', 'непрерывность'),
          ('agency', 'субъектность'),
        ]),
        _topic('legal', 'Legal English', 'Юридический английский',
            'formal register', [
          ('contractual', 'договорной'),
          ('liability', 'ответственность'),
          ('clause', 'пункт договора'),
          ('compliance', 'соответствие'),
          ('dispute', 'спор'),
          ('witness', 'свидетель'),
          ('evidence', 'доказательство'),
          ('verdict', 'вердикт'),
        ]),
        _topic('philosophy', 'Philosophy', 'Философия', 'abstract contrast', [
          ('ethics', 'этика'),
          ('logic', 'логика'),
          ('truth', 'истина'),
          ('reasoning', 'рассуждение'),
          ('existence', 'существование'),
          ('virtue', 'добродетель'),
          ('consciousness', 'сознание'),
          ('meaning', 'смысл'),
        ]),
        _topic('professional', 'Professional communication',
            'Профессиональная коммуникация', 'register control', [
          ('stakeholder', 'заинтересованная сторона'),
          ('alignment', 'согласованность'),
          ('briefing', 'брифинг'),
          ('deliverable', 'результат работы'),
          ('facilitate', 'содействовать'),
          ('escalate', 'передать выше'),
          ('prioritize', 'расставлять приоритеты'),
          ('transparent', 'прозрачный'),
        ]),
      ],
    };
  }
}

const Map<String, (String, String)> _exactExamples = {
  'A1:greetings:hello': ('Hello, I am Anna.', 'привет, я Анна.'),
  'A1:greetings:goodbye': (
    'Goodbye, see you tomorrow.',
    'до свидания, увидимся завтра.'
  ),
  'A1:greetings:please': ('Please open the book.', 'пожалуйста, открой книгу.'),
  'A1:greetings:thanks': ('Thanks for your help.', 'спасибо за помощь.'),
  'A1:greetings:sorry': ('Sorry, I am late.', 'извини, я опоздал.'),
  'A1:greetings:name': ('My name is Aida.', 'меня зовут Аида.'),
  'A1:greetings:welcome': (
    'Welcome to our class.',
    'добро пожаловать в наш класс.'
  ),
  'A1:greetings:friend': ('My friend is kind.', 'мой друг добрый.'),
  'A1:family:mother': ('My mother is kind.', 'моя мама добрая.'),
  'A1:family:father': ('My father is at home.', 'мой папа дома.'),
  'A1:family:sister': ('My sister is a student.', 'моя сестра ученица.'),
  'A1:family:brother': ('My brother is young.', 'мой брат молодой.'),
  'A1:family:child': ('The child is happy.', 'ребёнок счастлив.'),
  'A1:family:parents': ('My parents are at home.', 'мои родители дома.'),
  'A1:family:home': ('This is my home.', 'это мой дом.'),
  'A1:family:love': ('I love my family.', 'я люблю свою семью.'),
  'A1:numbers:one': ('I have one pen.', 'у меня одна ручка.'),
  'A1:numbers:two': ('I have two books.', 'у меня две книги.'),
  'A1:numbers:three': ('Three students are here.', 'здесь три ученика.'),
  'A1:numbers:ten': ('Ten apples are on the table.', 'десять яблок на столе.'),
  'A1:numbers:hundred': (
    'One hundred is a big number.',
    'сто — большое число.'
  ),
  'A1:numbers:first': ('This is my first lesson.', 'это мой первый урок.'),
  'A1:numbers:last': ('This is the last page.', 'это последняя страница.'),
  'A1:numbers:number': ('Write the number here.', 'напиши число здесь.'),
  'A1:food:bread': ('I eat bread.', 'я ем хлеб.'),
  'A1:food:water': ('I drink water.', 'я пью воду.'),
  'A1:food:apple': ('The apple is red.', 'яблоко красное.'),
  'A1:food:milk': ('Milk is in the glass.', 'молоко в стакане.'),
  'A1:food:rice': ('Rice is on the plate.', 'рис на тарелке.'),
  'A1:food:tea': ('Tea is hot.', 'чай горячий.'),
  'A1:food:breakfast': ('Breakfast is ready.', 'завтрак готов.'),
  'A1:food:hungry': ('I am hungry.', 'я голоден.'),
  'A1:school:school': (
    'My school is near my home.',
    'моя школа рядом с домом.'
  ),
  'A1:school:teacher': ('The teacher is in class.', 'учитель в классе.'),
  'A1:school:student': ('The student has a book.', 'у ученика есть книга.'),
  'A1:school:book': ('Open your book.', 'открой свою книгу.'),
  'A1:school:lesson': ('The lesson starts now.', 'урок начинается сейчас.'),
  'A1:school:pen': ('This pen is blue.', 'эта ручка синяя.'),
  'A1:school:desk': ('The book is on the desk.', 'книга на парте.'),
  'A1:school:answer': ('The answer is correct.', 'ответ правильный.'),
  'A1:routine:wake': ('I wake up at seven.', 'я просыпаюсь в семь.'),
  'A1:routine:sleep': ('I sleep at night.', 'я сплю ночью.'),
  'A1:routine:work': ('I work in the morning.', 'я работаю утром.'),
  'A1:routine:study': ('I study English.', 'я учу английский.'),
  'A1:routine:walk': ('I walk after school.', 'я гуляю после школы.'),
  'A1:routine:clean': ('I clean my room.', 'я убираю свою комнату.'),
  'A1:routine:cook': ('I cook dinner.', 'я готовлю ужин.'),
  'A1:routine:evening': ('In the evening, I read.', 'вечером я читаю.'),
};

const Map<String, String> _transcriptions = {
  'hello': '/həˈloʊ/',
  'goodbye': '/ˌɡʊdˈbaɪ/',
  'please': '/pliːz/',
  'thanks': '/θæŋks/',
  'sorry': '/ˈsɑːri/',
  'name': '/neɪm/',
  'welcome': '/ˈwelkəm/',
  'friend': '/frend/',
  'mother': '/ˈmʌðər/',
  'father': '/ˈfɑːðər/',
  'sister': '/ˈsɪstər/',
  'brother': '/ˈbrʌðər/',
  'child': '/tʃaɪld/',
  'parents': '/ˈperənts/',
  'home': '/hoʊm/',
  'love': '/lʌv/',
  'one': '/wʌn/',
  'two': '/tuː/',
  'three': '/θriː/',
  'ten': '/ten/',
  'hundred': '/ˈhʌndrəd/',
  'first': '/fɜːrst/',
  'last': '/læst/',
  'number': '/ˈnʌmbər/',
  'bread': '/bred/',
  'water': '/ˈwɔːtər/',
  'apple': '/ˈæpəl/',
  'milk': '/mɪlk/',
  'rice': '/raɪs/',
  'tea': '/tiː/',
  'breakfast': '/ˈbrekfəst/',
  'hungry': '/ˈhʌŋɡri/',
  'school': '/skuːl/',
  'teacher': '/ˈtiːtʃər/',
  'student': '/ˈstuːdənt/',
  'book': '/bʊk/',
  'lesson': '/ˈlesən/',
  'pen': '/pen/',
  'desk': '/desk/',
  'answer': '/ˈænsər/',
  'wake': '/weɪk/',
  'sleep': '/sliːp/',
  'work': '/wɜːrk/',
  'study': '/ˈstʌdi/',
  'walk': '/wɔːk/',
  'clean': '/kliːn/',
  'cook': '/kʊk/',
  'evening': '/ˈiːvnɪŋ/',
};

const _lessonKinds = [
  LessonKind.vocabulary,
  LessonKind.grammar,
  LessonKind.listening,
  LessonKind.translation,
  LessonKind.multipleChoice,
  LessonKind.matching,
  LessonKind.fillBlank,
];

_TopicSeed _topic(
  String id,
  String titleEn,
  String titleRu,
  String grammarRu,
  List<(String, String)> words,
) {
  return _TopicSeed(
    id: id,
    titleEn: titleEn,
    titleRu: titleRu,
    grammarRu: grammarRu,
    words: words.map((pair) => _WordPair(pair.$1, pair.$2)).toList(),
  );
}

class _TopicSeed {
  const _TopicSeed({
    required this.id,
    required this.titleEn,
    required this.titleRu,
    required this.grammarRu,
    required this.words,
  });

  final String id;
  final String titleEn;
  final String titleRu;
  final String grammarRu;
  final List<_WordPair> words;
}

class _WordPair {
  const _WordPair(this.english, this.russian);

  final String english;
  final String russian;
}
