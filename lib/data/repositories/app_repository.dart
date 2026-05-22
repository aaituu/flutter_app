import '../local/local_storage_service.dart';
import '../models/app_user.dart';
import '../models/user_progress.dart';
import 'learning_repository.dart';

class AuthResult {
  const AuthResult({
    required this.success,
    this.message,
    this.user,
  });

  final bool success;
  final String? message;
  final AppUser? user;
}

class AppRepository {
  AppRepository(this._storage, this.learningRepository);

  final LocalStorageService _storage;
  final LearningRepository learningRepository;

  bool get hasSeenOnboarding => _storage.hasSeenOnboarding;
  bool get isLoggedIn => _storage.isLoggedIn;

  AppUser? readUser() => _storage.readUser();
  UserProgress readProgress() => _storage.readProgress();

  Future<void> completeOnboarding() {
    return _storage.setHasSeenOnboarding(true);
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    String selectedLevel = 'A1',
  }) async {
    final user = AppUser(
      name: name.trim(),
      email: email.trim().toLowerCase(),
      password: password,
      selectedLevel: selectedLevel,
    );
    await _storage.saveUser(user);
    await _storage.saveProgress(
      UserProgress.initial(selectedLevel: selectedLevel),
    );
    await _storage.setLoggedIn(true);
    return AuthResult(success: true, user: user);
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final user = _storage.readUser();
    if (user == null) {
      return const AuthResult(
        success: false,
        message: 'Сохранённый аккаунт не найден. Сначала зарегистрируйтесь.',
      );
    }

    final matchesEmail = user.email == email.trim().toLowerCase();
    final matchesPassword = user.password == password;
    if (!matchesEmail || !matchesPassword) {
      return const AuthResult(
        success: false,
        message: 'Email или пароль неверный.',
      );
    }

    await _storage.setLoggedIn(true);
    return AuthResult(success: true, user: user);
  }

  Future<void> logout() {
    return _storage.setLoggedIn(false);
  }

  Future<void> saveUser(AppUser user) => _storage.saveUser(user);

  Future<void> saveProgress(UserProgress progress) {
    return _storage.saveProgress(progress);
  }
}
