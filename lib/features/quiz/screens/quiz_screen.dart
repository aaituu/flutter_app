import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/quiz_scoring.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/section_card.dart';
import '../../../data/models/lesson.dart';
import '../../../data/models/quiz_question.dart';
import '../../../features/auth/providers/session_provider.dart';
import '../../../features/shared/widgets/out_of_hearts_card.dart';
import '../providers/quiz_provider.dart';

class _QuizPalette {
  const _QuizPalette({
    required this.background,
    required this.surface,
    required this.border,
    required this.text,
    required this.muted,
    required this.correctPanel,
    required this.wrongPanel,
    required this.primaryButton,
    required this.primaryButtonText,
  });

  final Color background;
  final Color surface;
  final Color border;
  final Color text;
  final Color muted;
  final Color correctPanel;
  final Color wrongPanel;
  final Color primaryButton;
  final Color primaryButtonText;

  factory _QuizPalette.of(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return _QuizPalette(
      background: theme.scaffoldBackgroundColor,
      surface: isDark ? const Color(0xFF182832) : Colors.white,
      border: isDark ? const Color(0xFF344854) : const Color(0xFFE1E8DD),
      text: isDark ? const Color(0xFFF6FAFB) : AppTheme.ink,
      muted: isDark ? const Color(0xFF9FB1BC) : const Color(0xFF637064),
      correctPanel: isDark ? const Color(0xFF1E3A2A) : const Color(0xFFE9F9EF),
      wrongPanel: isDark ? const Color(0xFF402329) : const Color(0xFFFFEEE9),
      primaryButton: isDark ? AppTheme.lime : AppTheme.primaryGreen,
      primaryButtonText: isDark ? AppTheme.navy : Colors.white,
    );
  }
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final FlutterTts _tts = FlutterTts();
  QuizProvider? _quizProvider;
  Lesson? _lesson;
  bool _resultSaved = false;
  bool _ttsFailed = false;
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(0.42);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_quizProvider != null) {
      return;
    }

    final args = ModalRoute.of(context)?.settings.arguments;
    final session = context.read<SessionProvider>();
    _lesson = args is Lesson
        ? args
        : session.repository.learningRepository
            .levelById(session.progress.selectedLevel)
            .lessons
            .first;
    _quizProvider = QuizProvider(_lesson!);
  }

  @override
  void dispose() {
    _tts.stop();
    _quizProvider?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = _quizProvider;
    final lesson = _lesson;
    if (provider == null || lesson == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return ChangeNotifierProvider.value(
      value: provider,
      child: Consumer2<QuizProvider, SessionProvider>(
        builder: (context, quiz, session, _) {
          final palette = _QuizPalette.of(context);
          if (quiz.isFinished) {
            _saveResultOnce(context, quiz, lesson);
            return _QuizResult(lesson: lesson, quiz: quiz);
          }

          if (!session.hasHearts && !quiz.hasAnswered) {
            return Scaffold(
              backgroundColor: palette.background,
              appBar: _QuizAppBar(session: session),
              body: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(18),
                  child: OutOfHeartsCard(onRestored: () => setState(() {})),
                ),
              ),
            );
          }

          return Scaffold(
            backgroundColor: palette.background,
            appBar: _QuizAppBar(session: session),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 150),
              children: [
                _QuizProgress(quiz: quiz),
                const SizedBox(height: 18),
                _QuizQuestionCard(
                  question: quiz.currentQuestion,
                  answered: quiz.hasAnswered,
                  ttsFailed: _ttsFailed,
                  isSpeaking: _isSpeaking,
                  onPlayAudio: () => _playAudio(quiz.currentQuestion),
                ),
                const SizedBox(height: 18),
                if (quiz.currentQuestion.usesWordTiles)
                  _WordOrderTask(quiz: quiz)
                else
                  for (final option in quiz.currentQuestion.options)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _AnswerOption(
                        option: option,
                        question: quiz.currentQuestion,
                        selected: quiz.selectedAnswer == option,
                        answered: quiz.hasAnswered,
                        onTap: () => quiz.selectAnswer(option),
                      ),
                    ),
              ],
            ),
            bottomNavigationBar: _FeedbackPanel(
              quiz: quiz,
              onCheck: () => _checkAnswer(quiz),
              onNext: () => _nextQuestion(quiz),
            ),
          );
        },
      ),
    );
  }

  Future<void> _playAudio(QuizQuestion question) async {
    if (!context.read<SessionProvider>().progress.soundEffectsEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Звуки выключены в настройках')),
      );
      return;
    }
    final audioText = question.audioText;
    if (audioText == null || audioText.isEmpty) {
      return;
    }
    setState(() {
      _ttsFailed = false;
      _isSpeaking = true;
    });
    try {
      await _tts.stop();
      final result = await _tts.speak(audioText);
      if (result != 1 && mounted) {
        _showTtsFallback(question);
      }
    } catch (_) {
      if (mounted) {
        _showTtsFallback(question);
      }
    } finally {
      if (mounted) {
        setState(() => _isSpeaking = false);
      }
    }
  }

  void _showTtsFallback(QuizQuestion question) {
    setState(() => _ttsFailed = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Аудио недоступно. Подсказка: ${question.fallbackCue ?? 'попробуй позже'}.',
        ),
      ),
    );
  }

  void _checkAnswer(QuizProvider quiz) {
    quiz.submitAnswer();
  }

  void _nextQuestion(QuizProvider quiz) {
    quiz.nextQuestion();
    setState(() => _ttsFailed = false);
  }

  void _saveResultOnce(
    BuildContext context,
    QuizProvider quiz,
    Lesson lesson,
  ) {
    if (_resultSaved) {
      return;
    }
    _resultSaved = true;
    final passed = QuizScoring.isPassing(
      correct: quiz.correctAnswers,
      total: quiz.totalQuestions,
      passScore: AppConstants.quizPassScore,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        return;
      }
      final session = context.read<SessionProvider>();
      if (passed) {
        await session.completeLesson(
          lesson: lesson,
          correctAnswers: quiz.correctAnswers,
          totalAnswers: quiz.totalQuestions,
        );
      } else {
        await session.recordQuizMistakes(quiz.wrongTopics);
        await session.subtractHeartForFailedQuiz();
        await session.recordQuizAttempt(
          correctAnswers: quiz.correctAnswers,
          totalAnswers: quiz.totalQuestions,
        );
      }
    });
  }
}

class _QuizAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _QuizAppBar({required this.session});

  final SessionProvider session;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final palette = _QuizPalette.of(context);
    return AppBar(
      backgroundColor: palette.background,
      foregroundColor: palette.text,
      leading: IconButton(
        tooltip: 'Закрыть',
        onPressed: () => Navigator.of(context).pop(),
        icon: const Icon(Icons.close_rounded, size: 32),
      ),
      title: const Text('Квиз'),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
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
    );
  }
}

class _QuizProgress extends StatelessWidget {
  const _QuizProgress({required this.quiz});

  final QuizProvider quiz;

  @override
  Widget build(BuildContext context) {
    final palette = _QuizPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Задание ${quiz.currentNumber} из ${quiz.totalQuestions}',
          style: TextStyle(
            color: palette.muted,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: quiz.progress),
          duration: const Duration(milliseconds: 260),
          builder: (context, value, _) {
            return LinearProgressIndicator(
              value: value,
              minHeight: 10,
              color: AppTheme.lime,
              backgroundColor: palette.border,
              borderRadius: BorderRadius.circular(999),
            );
          },
        ),
      ],
    );
  }
}

class _QuizQuestionCard extends StatelessWidget {
  const _QuizQuestionCard({
    required this.question,
    required this.answered,
    required this.ttsFailed,
    required this.isSpeaking,
    required this.onPlayAudio,
  });

  final QuizQuestion question;
  final bool answered;
  final bool ttsFailed;
  final bool isSpeaking;
  final VoidCallback onPlayAudio;

  @override
  Widget build(BuildContext context) {
    final isListening = question.isListening;
    final palette = _QuizPalette.of(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Chip(
            label: Text(question.label),
            avatar:
                Icon(isListening ? Icons.hearing : Icons.task_alt, size: 18),
          ),
          const SizedBox(height: 14),
          Text(
            question.prompt,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: palette.text,
                  fontWeight: FontWeight.w900,
                ),
          ),
          if (isListening) ...[
            const SizedBox(height: 22),
            Row(
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.sky,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(164, 58),
                  ),
                  onPressed: onPlayAudio,
                  icon: Icon(isSpeaking ? Icons.graphic_eq : Icons.play_arrow),
                  label: Text(isSpeaking ? 'Звучит' : 'Слушать'),
                ),
                const SizedBox(width: 10),
                IconButton.filledTonal(
                  tooltip: 'Повторить аудио',
                  onPressed: onPlayAudio,
                  icon: const Icon(Icons.replay),
                ),
              ],
            ),
            if (ttsFailed && question.fallbackCue != null) ...[
              const SizedBox(height: 10),
              Text(
                'Подсказка: ${question.fallbackCue}',
                style: TextStyle(
                  color: palette.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
          if (answered) ...[
            const SizedBox(height: 14),
            Text(
              question.explanation ?? 'Ответ проверен.',
              style: TextStyle(
                color: palette.text,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (question.helper != null) ...[
              const SizedBox(height: 8),
              Text(
                question.helper!,
                style: TextStyle(color: palette.muted),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _AnswerOption extends StatelessWidget {
  const _AnswerOption({
    required this.option,
    required this.question,
    required this.selected,
    required this.answered,
    required this.onTap,
  });

  final String option;
  final QuizQuestion question;
  final bool selected;
  final bool answered;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = _QuizPalette.of(context);
    final isCorrect = question.isCorrect(option);
    final color = answered && isCorrect
        ? AppTheme.primaryGreen
        : answered && selected && !isCorrect
            ? AppTheme.coral
            : selected
                ? AppTheme.sky
                : palette.surface;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: answered ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected || (answered && isCorrect) ? color : palette.border,
            width: 2,
          ),
          boxShadow: [
            if (selected || (answered && isCorrect))
              BoxShadow(
                color: color.withValues(alpha: 0.22),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              answered && isCorrect
                  ? Icons.check_circle
                  : answered && selected
                      ? Icons.cancel
                      : Icons.circle_outlined,
              color: color == palette.surface ? palette.muted : Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                option,
                style: TextStyle(
                  color: color == palette.surface ? palette.text : Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WordOrderTask extends StatelessWidget {
  const _WordOrderTask({required this.quiz});

  final QuizProvider quiz;

  @override
  Widget build(BuildContext context) {
    final palette = _QuizPalette.of(context);
    final question = quiz.currentQuestion;
    final remaining = [...question.options];
    for (final selected in quiz.selectedTokens) {
      remaining.remove(selected);
    }
    final isCorrect =
        quiz.hasAnswered && question.isCorrect(quiz.selectedAnswer ?? '');

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question.type == QuestionType.listeningTranslation
                ? 'Твой перевод'
                : 'Твоя фраза',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: palette.text,
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 10),
          DragTarget<String>(
            onAcceptWithDetails: quiz.hasAnswered
                ? null
                : (details) => quiz.selectToken(details.data),
            builder: (context, candidateData, rejectedData) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 76),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: candidateData.isNotEmpty
                      ? AppTheme.sky.withValues(alpha: 0.20)
                      : quiz.hasAnswered
                          ? (isCorrect
                              ? AppTheme.primaryGreen.withValues(alpha: 0.10)
                              : AppTheme.coral.withValues(alpha: 0.10))
                          : palette.background,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: candidateData.isNotEmpty
                        ? AppTheme.sky
                        : quiz.hasAnswered
                            ? (isCorrect
                                ? AppTheme.primaryGreen
                                : AppTheme.coral)
                            : palette.border,
                  ),
                ),
                child: quiz.selectedTokens.isEmpty
                    ? Text(
                        'Перетащи или нажми на слова ниже.',
                        style: TextStyle(color: palette.muted),
                      )
                    : Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (var i = 0; i < quiz.selectedTokens.length; i++)
                            InputChip(
                              backgroundColor: palette.border,
                              labelStyle: TextStyle(color: palette.text),
                              label: Text(quiz.selectedTokens[i]),
                              onDeleted: quiz.hasAnswered
                                  ? null
                                  : () => quiz.removeTokenAt(i),
                            ),
                        ],
                      ),
              );
            },
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final token in remaining)
                Draggable<String>(
                  data: token,
                  feedback: Material(
                    color: Colors.transparent,
                    child: Chip(label: Text(token)),
                  ),
                  childWhenDragging: const SizedBox(width: 72, height: 42),
                  child: ActionChip(
                    backgroundColor: palette.background,
                    side: BorderSide(color: palette.border),
                    labelStyle: TextStyle(color: palette.text),
                    label: Text(token),
                    onPressed:
                        quiz.hasAnswered ? null : () => quiz.selectToken(token),
                  ),
                ),
            ],
          ),
          if (quiz.hasAnswered && !isCorrect) ...[
            const SizedBox(height: 12),
            Text(
              'Правильно: ${question.answer}',
              style: TextStyle(
                color: palette.text,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FeedbackPanel extends StatelessWidget {
  const _FeedbackPanel({
    required this.quiz,
    required this.onCheck,
    required this.onNext,
  });

  final QuizProvider quiz;
  final VoidCallback onCheck;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final palette = _QuizPalette.of(context);
    final correct = quiz.hasAnswered &&
        quiz.currentQuestion.isCorrect(quiz.selectedAnswer ?? '');
    return Container(
      padding: EdgeInsets.fromLTRB(
        18,
        14,
        18,
        18 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: quiz.hasAnswered
            ? (correct ? palette.correctPanel : palette.wrongPanel)
            : palette.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        border: Border(top: BorderSide(color: palette.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (quiz.hasAnswered) ...[
            Row(
              children: [
                Icon(
                  correct ? Icons.check_circle : Icons.cancel,
                  color: correct ? AppTheme.lime : AppTheme.coral,
                ),
                const SizedBox(width: 8),
                Text(
                  correct ? 'Отлично!' : 'Почти получилось',
                  style: TextStyle(
                    color: correct ? AppTheme.lime : AppTheme.coral,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: palette.primaryButton,
              foregroundColor: palette.primaryButtonText,
              minimumSize: const Size.fromHeight(56),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            onPressed:
                quiz.hasAnswered ? onNext : (quiz.canSubmit ? onCheck : null),
            icon: Icon(
              quiz.hasAnswered
                  ? Icons.arrow_forward_rounded
                  : Icons.check_rounded,
            ),
            label: Text(
              quiz.hasAnswered
                  ? quiz.isLastQuestion
                      ? 'Показать результат'
                      : 'Продолжить'
                  : 'Проверить',
            ),
          ),
        ],
      ),
    );
  }
}

class _QuizResult extends StatelessWidget {
  const _QuizResult({
    required this.lesson,
    required this.quiz,
  });

  final Lesson lesson;
  final QuizProvider quiz;

  @override
  Widget build(BuildContext context) {
    final palette = _QuizPalette.of(context);
    final score = QuizScoring.scorePercent(
      correct: quiz.correctAnswers,
      total: quiz.totalQuestions,
    );
    final passed = QuizScoring.isPassing(
      correct: quiz.correctAnswers,
      total: quiz.totalQuestions,
      passScore: AppConstants.quizPassScore,
    );
    final xp = QuizScoring.xpReward(
      baseXp: lesson.xp,
      correct: quiz.correctAnswers,
      total: quiz.totalQuestions,
    );

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        title: const Text('Результат'),
        backgroundColor: palette.background,
        foregroundColor: palette.text,
      ),
      body: Container(
        color: palette.background,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: SectionCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: score),
                      duration: const Duration(milliseconds: 700),
                      builder: (context, value, _) {
                        return SizedBox.square(
                          dimension: 132,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CircularProgressIndicator(
                                value: value,
                                strokeWidth: 12,
                                color: passed
                                    ? AppTheme.primaryGreen
                                    : AppTheme.coral,
                              ),
                              Text(
                                '${(value * 100).round()}%',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.w900),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 22),
                    Text(
                      passed ? 'Отлично!' : 'Нужно ещё потренироваться',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      passed
                          ? 'Урок пройден. Следующий шаг открыт.'
                          : 'Для прохождения нужно 70%. За попытку снята 1 жизнь.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    if (passed)
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.88, end: 1),
                        duration: const Duration(milliseconds: 650),
                        curve: Curves.elasticOut,
                        builder: (context, value, child) =>
                            Transform.scale(scale: value, child: child),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            Chip(
                              avatar: const Icon(Icons.bolt, size: 18),
                              label: Text('+$xp опыта'),
                            ),
                            const Chip(
                              avatar: Icon(Icons.diamond_outlined, size: 18),
                              label: Text('Кристаллы получены'),
                            ),
                            const Chip(
                              avatar: Icon(Icons.workspace_premium, size: 18),
                              label: Text('Достижения обновлены'),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: passed ? 'Вернуться к пути' : 'Повторить урок',
                      icon: passed ? Icons.route : Icons.replay,
                      onPressed: () {
                        if (passed) {
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            AppRoutes.path,
                            ModalRoute.withName(AppRoutes.home),
                          );
                          return;
                        }
                        Navigator.of(context).pop();
                      },
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Navigator.of(context)
                          .pushNamedAndRemoveUntil(
                              AppRoutes.home, (_) => false),
                      child: const Text('Домой'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
