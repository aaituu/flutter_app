import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linguaboost/core/constants/app_routes.dart';
import 'package:linguaboost/data/local/local_storage_service.dart';
import 'package:linguaboost/data/repositories/app_repository.dart';
import 'package:linguaboost/data/repositories/learning_repository.dart';
import 'package:linguaboost/features/auth/providers/session_provider.dart';
import 'package:linguaboost/features/auth/screens/login_screen.dart';
import 'package:linguaboost/features/auth/screens/register_screen.dart';
import 'package:linguaboost/features/home/screens/home_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('register validates input and creates a local account',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final setup = await _testSetup();

    await tester.pumpWidget(_app(setup, const RegisterScreen()));

    await tester.tap(find.byKey(const Key('registerSubmit')));
    await tester.pump();
    expect(find.text('Поле "Имя" обязательно'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('registerName')), 'Aida');
    await tester.enterText(
        find.byKey(const Key('registerEmail')), 'aida@test.com');
    await tester.enterText(
        find.byKey(const Key('registerPassword')), 'secret1');
    await tester.ensureVisible(find.byKey(const Key('registerSubmit')));
    await tester.tap(find.byKey(const Key('registerSubmit')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(setup.session.user?.email, 'aida@test.com');
    expect(find.text('LinguaBoost'), findsWidgets);
  });

  testWidgets('login accepts saved user credentials', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final setup = await _testSetup();
    await setup.repository.register(
      name: 'Aida',
      email: 'aida@test.com',
      password: 'secret1',
    );
    await setup.repository.logout();
    await setup.session.load();

    await tester.pumpWidget(_app(setup, const LoginScreen()));
    await tester.enterText(
        find.byKey(const Key('loginEmail')), 'aida@test.com');
    await tester.enterText(find.byKey(const Key('loginPassword')), 'secret1');
    await tester.tap(find.byKey(const Key('loginSubmit')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(setup.session.isAuthenticated, isTrue);
    expect(find.text('LinguaBoost'), findsWidgets);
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
        AppRoutes.register: (_) => const RegisterScreen(),
        AppRoutes.login: (_) => const LoginScreen(),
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
