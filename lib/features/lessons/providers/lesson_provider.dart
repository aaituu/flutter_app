import 'package:flutter/foundation.dart';

class LessonProvider extends ChangeNotifier {
  bool showVocabulary = true;

  void toggleVocabulary() {
    showVocabulary = !showVocabulary;
    notifyListeners();
  }
}
