import 'package:flutter/foundation.dart';

class DictionaryProvider extends ChangeNotifier {
  String query = '';
  String level = 'Все';

  void updateQuery(String value) {
    query = value;
    notifyListeners();
  }

  void updateLevel(String value) {
    level = value;
    notifyListeners();
  }
}
