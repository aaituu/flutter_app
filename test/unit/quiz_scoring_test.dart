import 'package:flutter_test/flutter_test.dart';
import 'package:linguaboost/core/utils/quiz_scoring.dart';

void main() {
  group('QuizScoring', () {
    test('calculates score percentage', () {
      expect(QuizScoring.scorePercent(correct: 7, total: 10), 0.7);
      expect(QuizScoring.scorePercent(correct: 0, total: 0), 0);
    });

    test('uses a 70 percent pass score', () {
      expect(QuizScoring.isPassing(correct: 7, total: 10), isTrue);
      expect(QuizScoring.isPassing(correct: 6, total: 10), isFalse);
    });

    test('rewards XP based on quiz performance', () {
      expect(QuizScoring.xpReward(baseXp: 20, correct: 5, total: 5), 40);
      expect(QuizScoring.xpReward(baseXp: 20, correct: 0, total: 5), 20);
    });
  });
}
