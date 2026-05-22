import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/decorative_background.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../data/models/vocabulary_word.dart';
import '../../../features/auth/providers/session_provider.dart';
import '../providers/flashcard_provider.dart';

class FlashcardsScreen extends StatefulWidget {
  const FlashcardsScreen({super.key});

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> {
  final FlutterTts _tts = FlutterTts();
  final FlashcardProvider _cards = FlashcardProvider();
  String? _loadedLevel;

  @override
  void initState() {
    super.initState();
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(0.45);
  }

  @override
  void dispose() {
    _tts.stop();
    _cards.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final words = session.repository.learningRepository.wordsByLevel(
      session.progress.selectedLevel,
    );
    if (_loadedLevel != session.progress.selectedLevel) {
      _loadedLevel = session.progress.selectedLevel;
      _cards.startSession(words, notify: false);
    }

    return ChangeNotifierProvider.value(
      value: _cards,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Карточки'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton.tonalIcon(
                key: const Key('savedFlashcardsButton'),
                onPressed: () => _showSavedWords(context, session),
                icon: const Icon(Icons.star, size: 18),
                label: Text('${session.progress.favoriteWordIds.length}'),
              ),
            ),
          ],
        ),
        bottomNavigationBar: const AppBottomNav(currentIndex: 2),
        body: DecorativeBackground(
          child: Consumer<FlashcardProvider>(
            builder: (context, provider, _) {
              final word = provider.currentWord;
              if (word == null || provider.isFinished) {
                return _FinishedCards(onRestart: provider.restart);
              }

              return LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: 430,
                          minHeight: constraints.maxHeight - 36,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${provider.currentNumber}/${provider.total} · ${session.progress.selectedLevel}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(
                                          fontWeight: FontWeight.w900,
                                        ),
                                  ),
                                ),
                                Chip(
                                  avatar: const Icon(Icons.school, size: 18),
                                  label: Text(session.progress.selectedLevel),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            _SwipeableFlashcard(
                              key: ValueKey(word.id),
                              onSave: () =>
                                  _saveAndNext(context, provider, word),
                              onSkip: provider.next,
                              child: _FlipCard(
                                word: word,
                                showBack: provider.showBack,
                                onTap: provider.flip,
                                onSpeak: () => _speak(word.english),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: provider.next,
                                    icon: const Icon(Icons.close),
                                    label: const Text('Пропустить'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: PrimaryButton(
                                    key: const Key('saveFlashcardButton'),
                                    label: 'Сохранить',
                                    icon: Icons.star_border,
                                    onPressed: () =>
                                        _saveAndNext(context, provider, word),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _speak(String text) async {
    if (!context.read<SessionProvider>().progress.soundEffectsEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Звуки выключены в настройках'),
        ),
      );
      return;
    }
    try {
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Аудио недоступно на этом устройстве')),
      );
    }
  }

  Future<void> _saveAndNext(
    BuildContext context,
    FlashcardProvider provider,
    VocabularyWord word,
  ) async {
    await context.read<SessionProvider>().saveFavoriteWord(word.id);
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Сохранено')));
    provider.next();
  }

  void _showSavedWords(BuildContext context, SessionProvider session) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Consumer<SessionProvider>(
          builder: (context, liveSession, _) {
            final liveSavedWords = liveSession.progress.favoriteWordIds
                .map(liveSession.repository.learningRepository.wordById)
                .whereType<VocabularyWord>()
                .toList()
              ..sort((a, b) => a.english.compareTo(b.english));

            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.78,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Мои карточки',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 6),
                      Text('Сохранено слов: ${liveSavedWords.length}'),
                      const SizedBox(height: 14),
                      if (liveSavedWords.isEmpty)
                        const _SavedWordsEmpty()
                      else
                        Flexible(
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: liveSavedWords.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final word = liveSavedWords[index];
                              return _SavedWordTile(
                                word: word,
                                onRemove: () =>
                                    liveSession.toggleFavoriteWord(word.id),
                                onSpeak: () => _speak(word.english),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _SavedWordsEmpty extends StatelessWidget {
  const _SavedWordsEmpty();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.star_border,
              size: 54,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 10),
            const Text(
              'Пока нет сохранённых слов. Смахни карточку вправо или нажми «Сохранить».',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _SavedWordTile extends StatelessWidget {
  const _SavedWordTile({
    required this.word,
    required this.onRemove,
    required this.onSpeak,
  });

  final VocabularyWord word;
  final VoidCallback onRemove;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      tileColor: Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      leading: IconButton.filledTonal(
        tooltip: 'Произнести',
        onPressed: onSpeak,
        icon: const Icon(Icons.volume_up_outlined),
      ),
      title: Text(
        word.english,
        style: const TextStyle(fontWeight: FontWeight.w900),
      ),
      subtitle:
          Text('${word.transcription}\n${word.translation} · ${word.example}'),
      isThreeLine: true,
      trailing: IconButton(
        tooltip: 'Убрать',
        onPressed: onRemove,
        icon: const Icon(Icons.star, color: Colors.amber),
      ),
    );
  }
}

class _FinishedCards extends StatelessWidget {
  const _FinishedCards({required this.onRestart});

  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.style, size: 80, color: AppTheme.primaryGreen),
            const SizedBox(height: 18),
            Text(
              'Сессия завершена',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            const Text('Ты прошёл все слова уровня без повторов.'),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Начать заново',
              icon: Icons.refresh,
              onPressed: onRestart,
            ),
          ],
        ),
      ),
    );
  }
}

class _SwipeableFlashcard extends StatefulWidget {
  const _SwipeableFlashcard({
    super.key,
    required this.child,
    required this.onSave,
    required this.onSkip,
  });

  final Widget child;
  final VoidCallback onSave;
  final VoidCallback onSkip;

  @override
  State<_SwipeableFlashcard> createState() => _SwipeableFlashcardState();
}

class _SwipeableFlashcardState extends State<_SwipeableFlashcard> {
  double _dragX = 0;

  @override
  Widget build(BuildContext context) {
    final saveOpacity = (_dragX / 90).clamp(0.0, 1.0);
    final skipOpacity = (-_dragX / 90).clamp(0.0, 1.0);

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragUpdate: (details) {
        setState(() {
          _dragX = (_dragX + details.delta.dx).clamp(-120.0, 120.0);
        });
      },
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        final shouldSave = _dragX > 72 || velocity > 420;
        final shouldSkip = _dragX < -72 || velocity < -420;
        setState(() => _dragX = 0);
        if (shouldSave) {
          widget.onSave();
        } else if (shouldSkip) {
          widget.onSkip();
        }
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: saveOpacity,
              child: const _SwipeCue(
                alignment: Alignment.centerLeft,
                color: AppTheme.primaryGreen,
                icon: Icons.star,
                label: 'Сохранить',
              ),
            ),
          ),
          Positioned.fill(
            child: Opacity(
              opacity: skipOpacity,
              child: const _SwipeCue(
                alignment: Alignment.centerRight,
                color: AppTheme.coral,
                icon: Icons.skip_next,
                label: 'Пропустить',
              ),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            transform: Matrix4.translationValues(_dragX, 0, 0)
              ..rotateZ(_dragX / 900),
            child: widget.child,
          ),
        ],
      ),
    );
  }
}

class _SwipeCue extends StatelessWidget {
  const _SwipeCue({
    required this.alignment,
    required this.color,
    required this.icon,
    required this.label,
  });

  final Alignment alignment;
  final Color color;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 34),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _FlipCard extends StatelessWidget {
  const _FlipCard({
    required this.word,
    required this.showBack,
    required this.onTap,
    required this.onSpeak,
  });

  final VocabularyWord word;
  final bool showBack;
  final VoidCallback onTap;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: showBack ? math.pi : 0),
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeInOut,
        builder: (context, value, _) {
          final isBack = value > math.pi / 2;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(value),
            child: Container(
              height: 390,
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isBack
                      ? [AppTheme.sky, const Color(0xFF5B7CFA)]
                      : [AppTheme.primaryGreen, AppTheme.darkGreen],
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 24,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()..rotateY(isBack ? math.pi : 0),
                child: isBack
                    ? _Back(word: word)
                    : _Front(word: word, onSpeak: onSpeak),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Front extends StatelessWidget {
  const _Front({required this.word, required this.onSpeak});

  final VocabularyWord word;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton.filled(
          iconSize: 34,
          onPressed: onSpeak,
          icon: const Icon(Icons.volume_up_outlined),
        ),
        const SizedBox(height: 20),
        Text(
          word.english,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
        ),
        const SizedBox(height: 10),
        Text(
          word.transcription,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white.withValues(alpha: 0.88),
              ),
        ),
        const SizedBox(height: 24),
        Text(
          'Нажми, чтобы увидеть перевод',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.78),
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _Back extends StatelessWidget {
  const _Back({required this.word});

  final VocabularyWord word;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          word.translation,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
        ),
        const SizedBox(height: 20),
        Text(
          word.example,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.9),
              ),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 8,
          alignment: WrapAlignment.center,
          children: [
            Chip(label: Text(word.topic)),
            Chip(label: Text(word.difficulty)),
          ],
        ),
      ],
    );
  }
}
