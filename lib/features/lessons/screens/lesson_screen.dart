import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/decorative_background.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/section_card.dart';
import '../../../data/models/lesson.dart';
import '../../../data/models/vocabulary_word.dart';
import '../../../features/auth/providers/session_provider.dart';
import '../../../features/shared/widgets/out_of_hearts_card.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  final FlutterTts _tts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(0.45);
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final session = context.watch<SessionProvider>();
    final lesson = args is Lesson
        ? args
        : session.repository.learningRepository
            .levelById(session.progress.selectedLevel)
            .lessons
            .first;
    final locked = !session.isLessonUnlocked(lesson);

    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.title),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Row(
              children: [
                const Icon(Icons.favorite, color: AppTheme.coral),
                const SizedBox(width: 4),
                Text(
                  '${session.progress.hearts}',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.diamond_outlined, color: AppTheme.sky),
                const SizedBox(width: 4),
                Text(
                  '${session.progress.gems}',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ),
        ],
      ),
      body: DecorativeBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
          children: [
            _LessonIntro(lesson: lesson, locked: locked),
            const SizedBox(height: 18),
            if (locked)
              SectionCard(
                color: Colors.grey.shade100,
                child: const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.lock_outline),
                  title: Text('Урок закрыт'),
                  subtitle: Text(
                    'Пройди предыдущий урок, чтобы открыть этот шаг.',
                  ),
                ),
              )
            else ...[
              _TheorySection(lesson: lesson),
              const SizedBox(height: 18),
              _VocabularySection(
                lesson: lesson,
                onSpeak: _speak,
              ),
              const SizedBox(height: 18),
              const _PracticePreview(),
              const SizedBox(height: 18),
              if (!session.hasHearts) ...[
                OutOfHeartsCard(
                  onRestored: () => setState(() {}),
                ),
                const SizedBox(height: 12),
              ],
              PrimaryButton(
                label: session.hasHearts ? 'Начать квиз' : 'Восстанови жизни',
                icon: session.hasHearts
                    ? Icons.quiz_outlined
                    : Icons.favorite_border,
                onPressed: session.hasHearts
                    ? () => Navigator.of(context)
                        .pushNamed(AppRoutes.quiz, arguments: lesson)
                    : () => showOutOfHeartsDialog(context),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _speak(String text) async {
    if (!context.read<SessionProvider>().progress.soundEffectsEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Звуки выключены в настройках')),
      );
      return;
    }
    try {
      await _tts.stop();
      final result = await _tts.speak(text);
      if (result != 1 && mounted) {
        _showAudioFallback();
      }
    } catch (_) {
      if (mounted) {
        _showAudioFallback();
      }
    }
  }

  void _showAudioFallback() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Аудио недоступно. Используй транскрипцию и пример.',
        ),
      ),
    );
  }
}

class _LessonIntro extends StatelessWidget {
  const _LessonIntro({
    required this.lesson,
    required this.locked,
  });

  final Lesson lesson;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      color: locked ? Colors.grey.shade200 : AppTheme.primaryGreen,
      child: Row(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.9, end: 1),
            duration: const Duration(milliseconds: 600),
            curve: Curves.elasticOut,
            builder: (context, value, child) =>
                Transform.scale(scale: value, child: child),
            child: CircleAvatar(
              radius: 34,
              backgroundColor: Colors.white.withValues(alpha: 0.24),
              foregroundColor: locked ? Colors.grey : Colors.white,
              child: Icon(locked ? Icons.lock : Icons.school, size: 32),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lesson.kindLabel,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: locked ? Colors.grey.shade700 : Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  lesson.description,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: locked ? Colors.grey.shade800 : Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                if (!locked) ...[
                  const SizedBox(height: 10),
                  Chip(
                    avatar: const Icon(Icons.bolt, size: 18),
                    label: Text('${lesson.xp} опыта'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TheorySection extends StatelessWidget {
  const _TheorySection({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppTheme.sky.withValues(alpha: 0.12),
                foregroundColor: AppTheme.sky,
                child: const Icon(Icons.lightbulb_outline),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Теория: ${lesson.grammarTopic}',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            lesson.theory,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          Text(
            'Правила',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          for (final rule in lesson.rules)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check_circle,
                      color: AppTheme.primaryGreen, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text(rule)),
                ],
              ),
            ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final example in lesson.examples)
                Chip(
                  avatar: const Icon(Icons.format_quote, size: 18),
                  label: Text(example),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VocabularySection extends StatelessWidget {
  const _VocabularySection({
    required this.lesson,
    required this.onSpeak,
  });

  final Lesson lesson;
  final ValueChanged<String> onSpeak;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Ключевые слова',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
        ),
        const SizedBox(height: 10),
        for (final word in lesson.vocabulary) ...[
          _WordCard(word: word, onSpeak: onSpeak),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _WordCard extends StatelessWidget {
  const _WordCard({
    required this.word,
    required this.onSpeak,
  });

  final VocabularyWord word;
  final ValueChanged<String> onSpeak;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      word.english,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      word.transcription,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Произнести ${word.english}',
                onPressed: () => onSpeak(word.english),
                icon: const Icon(Icons.volume_up_outlined),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                backgroundColor: AppTheme.primaryGreen.withValues(alpha: 0.12),
                label: Text(word.translation),
              ),
              Chip(
                avatar: const Icon(Icons.speed, size: 18),
                label: Text(word.difficulty),
              ),
              Chip(
                avatar: const Icon(Icons.category_outlined, size: 18),
                label: Text(word.topic),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            word.example,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

class _PracticePreview extends StatelessWidget {
  const _PracticePreview();

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppTheme.coral.withValues(alpha: 0.12),
                foregroundColor: AppTheme.coral,
                child: const Icon(Icons.extension_outlined),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Что будет в квизе',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'В уроке будут перевод, аудирование, соответствия, пропуски, порядок слов и выбор ответа. Точные задания откроются только в квизе.',
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              Chip(label: Text('Перевод')),
              Chip(label: Text('Аудирование')),
              Chip(label: Text('Соответствия')),
              Chip(label: Text('Пропуски')),
              Chip(label: Text('Порядок слов')),
              Chip(label: Text('Выбор ответа')),
            ],
          ),
        ],
      ),
    );
  }
}
