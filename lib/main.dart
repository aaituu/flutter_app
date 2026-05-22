import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/local/local_storage_service.dart';
import 'data/repositories/app_repository.dart';
import 'data/repositories/learning_repository.dart';
import 'features/auth/providers/session_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = await LocalStorageService.create();
  final learningRepository = LearningRepository();
  final appRepository = AppRepository(storage, learningRepository);

  runApp(
    MultiProvider(
      providers: [
        Provider<AppRepository>.value(value: appRepository),
        Provider<LearningRepository>.value(value: learningRepository),
        ChangeNotifierProvider(
          create: (_) => SessionProvider(appRepository)..load(),
        ),
      ],
      child: const LinguaBoostApp(),
    ),
  );
}
