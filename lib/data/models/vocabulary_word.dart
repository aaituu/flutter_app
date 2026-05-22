class VocabularyWord {
  const VocabularyWord({
    required this.id,
    required this.english,
    required this.transcription,
    required this.translation,
    required this.example,
    required this.level,
    required this.topic,
    required this.difficulty,
  });

  final String id;
  final String english;
  final String transcription;
  final String translation;
  final String example;
  final String level;
  final String topic;
  final String difficulty;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'english': english,
      'transcription': transcription,
      'translation': translation,
      'example': example,
      'level': level,
      'topic': topic,
      'difficulty': difficulty,
    };
  }
}
