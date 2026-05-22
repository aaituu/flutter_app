class QuizScoring {
  static double scorePercent({required int correct, required int total}) {
    if (total <= 0) {
      return 0;
    }
    return correct / total;
  }

  static bool isPassing({
    required int correct,
    required int total,
    double passScore = 0.70,
  }) {
    return scorePercent(correct: correct, total: total) >= passScore;
  }

  static int xpReward({
    required int baseXp,
    required int correct,
    required int total,
  }) {
    final multiplier = scorePercent(correct: correct, total: total);
    return baseXp + (multiplier * 20).round();
  }
}
