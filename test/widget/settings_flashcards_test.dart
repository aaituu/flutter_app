import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linguaboost/core/constants/app_constants.dart';
import 'package:linguaboost/core/constants/app_routes.dart';
import 'package:linguaboost/data/local/local_storage_service.dart';
import 'package:linguaboost/data/repositories/app_repository.dart';
import 'package:linguaboost/data/repositories/learning_repository.dart';
import 'package:linguaboost/features/auth/providers/session_provider.dart';
import 'package:linguaboost/features/auth/screens/login_screen.dart';
import 'package:linguaboost/features/flashcards/screens/flashcards_screen.dart';
import 'package:linguaboost/features/health/screens/health_screen.dart';
import 'package:linguaboost/features/home/screens/home_screen.dart';
import 'package:linguaboost/features/levels/screens/learning_path_screen.dart';
import 'package:linguaboost/features/levels/screens/level_selection_screen.dart';
import 'package:linguaboost/features/profile/screens/profile_screen.dart';
import 'package:linguaboost/features/settings/screens/settings_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const ttsChannel = MethodChannel('flutter_tts');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ttsChannel, (_) async => 1);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ttsChannel, null);
  });

  testWidgets('settings switches persist and heart restore works',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final setup = await _testSetup();

    await tester.pumpWidget(_app(setup, const SettingsScreen()));

    expect(setup.session.progress.soundEffectsEnabled, isTrue);
    await tester.tap(find.byKey(const Key('soundEffectsSwitch')));
    await tester.pumpAndSettle();
    expect(setup.session.progress.soundEffectsEnabled, isFalse);
    expect(find.text('Звуки и произношение выключены'), findsOneWidget);

    await tester.tap(find.byKey(const Key('practiceRemindersSwitch')));
    await tester.pumpAndSettle();
    expect(setup.session.progress.practiceRemindersEnabled, isFalse);

    await tester.tap(find.byKey(const Key('themeModeSwitch')));
    await tester.pumpAndSettle();
    expect(setup.session.progress.useDarkTheme, isTrue);

    await tester.ensureVisible(find.byKey(const Key('restoreHeartsButton')));
    await tester.pump();
    final fullButton = tester
        .widget<FilledButton>(find.byKey(const Key('restoreHeartsButton')));
    expect(fullButton.onPressed, isNull);

    final gemsBefore = setup.session.progress.gems;
    await setup.session.subtractHeartForFailedQuiz();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('restoreHeartsButton')));
    await tester.pump();
    final refillButton = tester
        .widget<FilledButton>(find.byKey(const Key('restoreHeartsButton')));
    expect(refillButton.onPressed, isNotNull);

    await tester.tap(find.byKey(const Key('restoreHeartsButton')));
    await tester.pumpAndSettle();
    expect(setup.session.progress.hearts, AppConstants.maxHearts);
    expect(
      setup.session.progress.gems,
      gemsBefore - AppConstants.heartRefillGemCost,
    );
  });

  testWidgets('flashcards save words and show saved cards list',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final setup = await _testSetup();

    await tester.pumpWidget(_app(setup, const FlashcardsScreen()));
    await tester.pump(const Duration(milliseconds: 500));

    expect(setup.session.progress.favoriteWordIds, isEmpty);
    await tester.ensureVisible(find.byKey(const Key('saveFlashcardButton')));
    await tester.tap(find.byKey(const Key('saveFlashcardButton')));
    await tester.pump(const Duration(milliseconds: 500));

    expect(setup.session.progress.favoriteWordIds.length, 1);
    await tester.tap(find.byKey(const Key('savedFlashcardsButton')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Мои карточки'), findsOneWidget);
    expect(find.text('Сохранено слов: 1'), findsOneWidget);
  });
}

Future<_Setup> _testSetup() async {
  final storage = await LocalStorageService.create();
  final learningRepository = LearningRepository();
  final repository = AppRepository(storage, learningRepository);
  final session = SessionProvider(repository);
  await session.load();
  return _Setup(repository, learningRepository, session);
}

Widget _app(_Setup setup, Widget home) {
  return MultiProvider(
    providers: [
      Provider<AppRepository>.value(value: setup.repository),
      Provider<LearningRepository>.value(value: setup.learningRepository),
      ChangeNotifierProvider<SessionProvider>.value(value: setup.session),
    ],
    child: MaterialApp(
      home: home,
      routes: {
        AppRoutes.home: (_) => const HomeScreen(),
        AppRoutes.login: (_) => const LoginScreen(),
        AppRoutes.levels: (_) => const LevelSelectionScreen(),
        AppRoutes.path: (_) => const LearningPathScreen(),
        AppRoutes.settings: (_) => const SettingsScreen(),
        AppRoutes.flashcards: (_) => const FlashcardsScreen(),
        AppRoutes.health: (_) => const HealthScreen(),
        AppRoutes.profile: (_) => const ProfileScreen(),
      },
    ),
  );
}

class _Setup {
  const _Setup(this.repository, this.learningRepository, this.session);

  final AppRepository repository;
  final LearningRepository learningRepository;
  final SessionProvider session;
}
