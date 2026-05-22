import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';
import '../models/user_progress.dart';

class LocalStorageService {
  LocalStorageService(this._prefs);

  static Future<LocalStorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStorageService(prefs);
  }

  final SharedPreferences _prefs;

  static const _userKey = 'linguaboost_user';
  static const _progressKey = 'linguaboost_progress';
  static const _onboardingKey = 'linguaboost_onboarding_seen';
  static const _loggedInKey = 'linguaboost_logged_in';

  bool get hasSeenOnboarding => _prefs.getBool(_onboardingKey) ?? false;

  Future<void> setHasSeenOnboarding(bool value) {
    return _prefs.setBool(_onboardingKey, value);
  }

  bool get isLoggedIn => _prefs.getBool(_loggedInKey) ?? false;

  Future<void> setLoggedIn(bool value) {
    return _prefs.setBool(_loggedInKey, value);
  }

  AppUser? readUser() {
    final raw = _prefs.getString(_userKey);
    if (raw == null) {
      return null;
    }
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return AppUser.fromJson(json);
  }

  Future<void> saveUser(AppUser user) {
    return _prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  UserProgress readProgress() {
    final raw = _prefs.getString(_progressKey);
    if (raw == null) {
      final user = readUser();
      return UserProgress.initial(selectedLevel: user?.selectedLevel ?? 'A1');
    }
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return UserProgress.fromJson(json);
  }

  Future<void> saveProgress(UserProgress progress) {
    return _prefs.setString(_progressKey, jsonEncode(progress.toJson()));
  }
}
