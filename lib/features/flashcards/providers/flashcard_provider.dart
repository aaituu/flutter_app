import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../data/models/vocabulary_word.dart';

class FlashcardProvider extends ChangeNotifier {
  final List<VocabularyWord> _queue = [];
  int _position = 0;
  bool showBack = false;

  VocabularyWord? get currentWord {
    if (_queue.isEmpty || _position >= _queue.length) {
      return null;
    }
    return _queue[_position];
  }

  int get currentNumber => _queue.isEmpty ? 0 : _position + 1;
  int get total => _queue.length;
  bool get isFinished => _queue.isNotEmpty && _position >= _queue.length;

  void startSession(List<VocabularyWord> words, {bool notify = true}) {
    _queue
      ..clear()
      ..addAll(words);
    _queue.shuffle(Random());
    _position = 0;
    showBack = false;
    if (notify) {
      notifyListeners();
    }
  }

  void flip() {
    showBack = !showBack;
    notifyListeners();
  }

  void next() {
    if (_queue.isEmpty) {
      return;
    }
    _position += 1;
    showBack = false;
    notifyListeners();
  }

  void restart() {
    _queue.shuffle(Random());
    _position = 0;
    showBack = false;
    notifyListeners();
  }
}
