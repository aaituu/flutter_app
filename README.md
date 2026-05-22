# LinguaBoost

LinguaBoost is a cross-platform Flutter mobile application for learning English with a Russian user interface. It includes CEFR levels from A1 to C2, a gamified lesson path, theory-based lessons, quizzes, flashcards, a dictionary, progress analytics, hearts, rewards, streaks, themes, and local persistence.

The project is designed as a university final project and a production-ready presentation build. It uses Flutter, Dart, Material 3, Provider, SharedPreferences, and an offline-first approach.

## Project Aim

The aim of LinguaBoost is to give learners a clear and motivating path for English practice:

```text
Choose a level -> study theory and vocabulary -> practice -> pass a quiz -> earn XP -> unlock the next lesson
```

The application is inspired by gamified language-learning logic, but it does not copy copyrighted logos, mascots, names, texts, or assets. All UI elements, icons, colors, and learning content are original for this project.

## Main Features

- Local registration and login.
- Local form validation for name, email, and password.
- Persistent user account, selected level, progress, hearts, gems, settings, and saved words.
- Russian application interface for learners studying English.
- English learning content with Russian translations.
- CEFR levels: A1, A2, B1, B2, C1, and C2.
- 3 units per level and 15 lessons per level.
- 90 total lessons and 288 vocabulary words.
- Sequential lesson locking and unlocking.
- Large theory and vocabulary section before quiz start.
- Safe quiz preview that does not reveal exact answers.
- Quiz types: multiple choice, translation, listening, matching, fill in the blank, and word order.
- Text-to-Speech listening practice using `flutter_tts`.
- Word-order tasks with tap and drag-and-drop support.
- 70% quiz pass score.
- Hearts decrease only when the whole quiz is failed.
- Successful quiz attempts do not remove hearts.
- Lessons and quizzes are blocked when hearts reach zero.
- Hearts can be restored by recovery timer, review practice, or gems.
- Independent flashcards section.
- Flashcards with English word, transcription, TTS pronunciation, Russian translation, and example sentence.
- Swipe right to save a flashcard and swipe left to skip it.
- Saved flashcards list is always available from the star button in the Flashcards AppBar.
- Dictionary with search, level filter, word details, and favorite words.
- Profile with avatar, XP, selected level, streak, accuracy, saved words, and achievements.
- Health screen with hearts status and restore actions.
- Rewards screen with achievement cards.
- Light and dark themes for the whole application.
- Settings persist theme, sound, reminders, and daily XP goal.
- Debug banner disabled.
- Android release APK build support.

## Screens

The app includes the following main screens:

- Splash
- Onboarding
- Login
- Register
- Home
- Level Selection
- Learning Path
- Lesson
- Quiz
- Flashcards
- Dictionary
- Progress
- Profile
- Rewards
- Health
- Settings

Note: the Settings shortcut was intentionally removed from the Home practice grid. Settings remain available from the Profile screen.

## Project Structure

```text
lib/
  main.dart
  app.dart
  core/
    constants/
    theme/
    utils/
    widgets/
  data/
    local/
    models/
    repositories/
  features/
    auth/
    dictionary/
    flashcards/
    health/
    home/
    lessons/
    levels/
    profile/
    progress/
    quiz/
    rewards/
    settings/
    shared/
test/
  unit/
  widget/
```

## Architecture

LinguaBoost follows a lightweight MVVM and Clean Architecture style:

- `data/models` contains app models such as user, progress, lesson, vocabulary, quiz question, level, and achievement.
- `data/local` contains local storage logic using SharedPreferences.
- `data/repositories` contains the app repository and the learning content repository.
- `features/*/providers` contains feature state and business logic using `ChangeNotifier`.
- `features/*/screens` contains screen-level UI.
- `features/*/widgets` contains feature-specific reusable widgets.
- `core/constants` contains route names and app constants.
- `core/theme` contains Material 3 light and dark themes.
- `core/utils` contains validators, progress calculation, and quiz scoring.
- `core/widgets` contains shared UI components.

## Technologies Used

- Flutter
- Dart
- Material 3
- Provider
- SharedPreferences
- flutter_tts
- Flutter test framework

## Learning Data

The learning content is generated in:

```text
lib/data/repositories/learning_repository.dart
```

Levels and topics:

- A1: greetings, family, numbers, food, school, daily routine.
- A2: travel, health, shopping, directions, weather, hobbies.
- B1: work, environment, technology, culture, education, communication.
- B2: society, media, business, science, relationships, opinions.
- C1: academic English, politics, economics, psychology, literature, formal writing.
- C2: advanced idioms, debate, abstract ideas, legal English, philosophy, professional communication.

A1 uses short and natural beginner examples such as:

- `Hello, I am Anna.`
- `I drink water.`
- `My mother is kind.`
- `I study English.`

Higher levels use more advanced vocabulary and topics.

## Lesson Flow

Each lesson follows this flow:

```text
Lesson intro -> theory and rules -> vocabulary cards -> practice preview -> quiz -> result -> reward -> next lesson unlock
```

The lesson screen does not reveal exact quiz answers before the quiz starts. It only shows a general practice preview: translation, listening, matching, fill in the blank, word order, and multiple choice.

## Quiz Logic

- Questions are randomized when the quiz starts.
- Answer options are randomized.
- The answer is hidden until the user taps `Check`.
- Feedback appears after each submitted answer.
- The user continues to the next question with `Continue`.
- The pass score is 70%.
- Passing a quiz completes the lesson, adds XP and gems, updates accuracy, and unlocks the next lesson.
- Failing a quiz does not unlock the next lesson.
- One heart is removed only after a failed full quiz attempt.
- Weak topics are saved for progress analytics.

## Hearts Logic

- The user starts with 5 hearts.
- Wrong answers inside a quiz do not remove hearts immediately.
- One heart is removed only if the final quiz score is below 70%.
- If hearts reach 0, lesson and quiz attempts are blocked.
- Hearts can be restored by:
  - recovery timer;
  - review practice;
  - gems.
- Hearts and recovery timestamps are saved locally.

## Listening and Text-to-Speech

Listening tasks use `flutter_tts`.

The app does not display the listening answer before submission.

Listening task types:

- Listen to an English word and choose the Russian translation.
- Listen to an English sentence and build the Russian translation.
- Listen to an English sentence and choose the correct meaning.
- Listen to an English sentence and choose the missing word.
- Listen and arrange the English sentence from shuffled word tiles.

If TTS is not available on the device, the app shows a clear fallback message.

## Flashcards

Flashcards are separate from lessons and can be opened from the bottom navigation or Home practice grid.

Flashcard behavior:

- Words are generated from the currently selected level.
- Words do not repeat within one session.
- Front side: English word, transcription, and pronunciation button.
- Back side: Russian translation and example sentence.
- Tap flips the card.
- Swipe right saves the word.
- Swipe left skips the word.
- The star button in the AppBar opens saved flashcards.
- Saved flashcards show English word, transcription, translation, and example.
- Saved flashcards can be removed from the saved list.

## Dictionary

The dictionary includes:

- all vocabulary words;
- search by English word, Russian translation, or topic;
- level filter;
- word detail bottom sheet;
- favorite/saved words.

## Settings

Settings are saved locally as part of user progress:

- Dark Theme changes the theme of the whole app.
- Sounds controls TTS pronunciation in lessons, quizzes, and flashcards.
- Practice Reminders controls the reminder card on the Home screen.
- Daily Goal changes the daily XP target.
- Hearts can be restored with gems only when hearts are not full.
- Review practice restores 1 heart and adds 3 XP when a heart is missing.

Settings are available from the Profile screen.

## Profile and Analytics

The Profile and Progress areas show:

- total XP;
- completed lessons;
- selected level;
- current streak;
- quiz accuracy;
- weak topics;
- saved words;
- difficult words;
- gems;
- achievements.

## Android Production Readiness

- App name: `LinguaBoost`
- Android package name: `com.linguaboost.app`
- Android namespace: `com.linguaboost.app`
- Material 3 enabled.
- Debug banner disabled.
- Adaptive Android launcher icon configured.
- Release APK build works.

For a real Play Store release, replace the debug signing configuration with a private upload keystore in:

```text
android/app/build.gradle.kts
```

## Setup

Install dependencies:

```bash
flutter pub get
```

If Flutter is not available in PATH in this workspace:

```bash
/Users/balgynyerlanqyzy/development/flutter/bin/flutter pub get
```

## Run in Android Studio

1. Open Android Studio.
2. Choose `Open`.
3. Select the `linguaboost` project folder.
4. Confirm the Flutter SDK path if Android Studio asks.
5. Run `Pub get`.
6. Select an Android emulator or a connected Android device.
7. Open `lib/main.dart`.
8. Press `Run`.

## Quality Checks

Required commands:

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

Local Flutter path for this machine:

```bash
/Users/balgynyerlanqyzy/development/flutter/bin/flutter pub get
/Users/balgynyerlanqyzy/development/flutter/bin/flutter analyze
/Users/balgynyerlanqyzy/development/flutter/bin/flutter test
/Users/balgynyerlanqyzy/development/flutter/bin/flutter build apk --release
```

## Tests

The project includes:

- unit tests for progress calculation;
- unit tests for quiz scoring;
- widget tests for registration and login;
- widget tests for lesson card states: locked, start, completed;
- widget tests for settings: sounds, reminders, theme, and hearts restore;
- widget tests for flashcards: saving a word and opening saved flashcards.

## Screenshots Placeholders

Add screenshots after running the app:

```text
screenshots/splash.png
screenshots/home.png
screenshots/path.png
screenshots/lesson.png
screenshots/quiz.png
screenshots/flashcards.png
screenshots/dictionary.png
screenshots/profile.png
screenshots/health.png
screenshots/rewards.png
```

## GitHub Deployment

The repository remote is:

```text
https://github.com/aaituu/flutter_app.git
```

Typical push commands:

```bash
git add .
git commit -m "Finalize LinguaBoost project"
git push -u origin main
```

If GitHub requires authentication, sign in with a valid GitHub account or configure a personal access token/SSH key before pushing.

## Defense Notes

LinguaBoost is defense-ready because it demonstrates:

- Flutter mobile UI development;
- Material 3 theming;
- local authentication;
- offline-first persistence;
- Provider-based state management;
- CEFR-based learning content;
- lesson locking and progress logic;
- fair hearts logic;
- quiz scoring and randomization;
- Text-to-Speech listening practice;
- independent flashcards;
- dictionary and saved words;
- profile analytics;
- achievements;
- Android release build readiness;
- passing analyze and test commands.

## Future Improvements

- Cloud account sync.
- Real recorded audio in addition to system TTS.
- Spaced repetition scheduling for flashcards.
- Kazakh interface localization.
- Teacher/admin content editor.
- Play Store signing, privacy policy, and production analytics.
