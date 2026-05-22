import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../data/models/lesson.dart';
import '../../../data/models/quiz_question.dart';

class QuizProvider extends ChangeNotifier {
  QuizProvider(this.lesson) {
    _questions = [...lesson.questions]..shuffle(Random());
  }

  final Lesson lesson;
  late final List<QuizQuestion> _questions;
  int _currentIndex = 0;
  int _correctAnswers = 0;
  final List<String> _wrongTopics = [];
  String? selectedAnswer;
  final List<String> selectedTokens = [];
  bool hasAnswered = false;

  List<QuizQuestion> get questions => _questions;
  QuizQuestion get currentQuestion => _questions[_currentIndex];
  int get currentNumber => _currentIndex + 1;
  int get totalQuestions => _questions.length;
  int get correctAnswers => _correctAnswers;
  List<String> get wrongTopics => List.unmodifiable(_wrongTopics);
  bool get isLastQuestion => _currentIndex == _questions.length - 1;
  bool get isFinished => _currentIndex >= _questions.length;
  double get progress => isFinished ? 1 : currentNumber / totalQuestions;
  bool get canSubmit {
    if (hasAnswered || isFinished) {
      return false;
    }
    if (currentQuestion.usesWordTiles) {
      return selectedTokens.isNotEmpty;
    }
    return selectedAnswer != null;
  }

  void selectAnswer(String answer) {
    if (hasAnswered) {
      return;
    }
    selectedAnswer = answer;
    notifyListeners();
  }

  void selectToken(String token) {
    if (hasAnswered || !currentQuestion.usesWordTiles) {
      return;
    }
    selectedTokens.add(token);
    selectedAnswer = selectedTokens.join(' ');
    notifyListeners();
  }

  void removeTokenAt(int index) {
    if (hasAnswered ||
        !currentQuestion.usesWordTiles ||
        index < 0 ||
        index >= selectedTokens.length) {
      return;
    }
    selectedTokens.removeAt(index);
    selectedAnswer = selectedTokens.isEmpty ? null : selectedTokens.join(' ');
    notifyListeners();
  }

  bool submitAnswer() {
    if (!canSubmit) {
      return false;
    }
    final isCorrect = currentQuestion.isCorrect(selectedAnswer!);
    if (isCorrect) {
      _correctAnswers += 1;
    } else {
      _wrongTopics.add(currentQuestion.topic);
    }
    hasAnswered = true;
    notifyListeners();
    return isCorrect;
  }

  void nextQuestion() {
    if (!hasAnswered) {
      return;
    }
    if (isLastQuestion) {
      _currentIndex = _questions.length;
    } else {
      _currentIndex += 1;
    }
    selectedAnswer = null;
    selectedTokens.clear();
    hasAnswered = false;
    notifyListeners();
  }
}
