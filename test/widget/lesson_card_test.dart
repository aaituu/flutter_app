import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linguaboost/features/lessons/widgets/lesson_path_button.dart';

void main() {
  testWidgets('lesson path button shows locked state and blocks taps',
      (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LessonPathButton(
            title: 'Vocabulary 1',
            subtitle: 'A1 lesson',
            isLocked: true,
            isCompleted: false,
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Закрыто'), findsOneWidget);
    await tester.tap(find.text('Закрыто'));
    expect(tapped, isFalse);
  });

  testWidgets('lesson path button shows unlocked and completed states',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              LessonPathButton(
                title: 'Grammar 1',
                subtitle: 'Ready',
                isLocked: false,
                isCompleted: false,
                onTap: () {},
              ),
              LessonPathButton(
                title: 'Listening 1',
                subtitle: 'Done',
                isLocked: false,
                isCompleted: true,
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Начать'), findsOneWidget);
    expect(find.text('Пройдено'), findsOneWidget);
  });
}
