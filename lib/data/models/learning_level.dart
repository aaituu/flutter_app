import 'lesson.dart';

class LearningUnit {
  const LearningUnit({
    required this.id,
    required this.title,
    required this.description,
    required this.lessons,
  });

  final String id;
  final String title;
  final String description;
  final List<Lesson> lessons;
}

class LearningLevel {
  const LearningLevel({
    required this.id,
    required this.title,
    required this.description,
    required this.units,
    required this.colorValue,
  });

  final String id;
  final String title;
  final String description;
  final List<LearningUnit> units;
  final int colorValue;

  List<Lesson> get lessons =>
      units.expand((unit) => unit.lessons).toList(growable: false);
}
