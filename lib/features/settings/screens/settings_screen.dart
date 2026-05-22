import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/section_card.dart';
import '../../../features/auth/providers/session_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final heartsAreFull = session.progress.hearts >= AppConstants.maxHearts;
    final canRefillWithGems = !heartsAreFull &&
        session.progress.gems >= AppConstants.heartRefillGemCost;

    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      bottomNavigationBar: const AppBottomNav(currentIndex: 4),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Цель на день',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                Text('${session.progress.dailyGoal} опыта в день'),
                Slider(
                  min: 10,
                  max: 100,
                  divisions: 9,
                  label: '${session.progress.dailyGoal} опыта',
                  value: session.progress.dailyGoal.toDouble(),
                  onChanged: (value) => session.updateDailyGoal(value.round()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            child: Column(
              children: [
                SwitchListTile(
                  key: const Key('practiceRemindersSwitch'),
                  contentPadding: EdgeInsets.zero,
                  value: session.progress.practiceRemindersEnabled,
                  onChanged: (value) async {
                    await session.updatePracticeReminders(value);
                    if (!context.mounted) {
                      return;
                    }
                    _showMessage(
                      context,
                      value ? 'Напоминания включены' : 'Напоминания выключены',
                    );
                  },
                  secondary: const Icon(Icons.notifications_outlined),
                  title: const Text('Напоминания о практике'),
                  subtitle: const Text('Сохраняются локально в профиле'),
                ),
                SwitchListTile(
                  key: const Key('soundEffectsSwitch'),
                  contentPadding: EdgeInsets.zero,
                  value: session.progress.soundEffectsEnabled,
                  onChanged: (value) async {
                    await session.updateSoundEffects(value);
                    if (!context.mounted) {
                      return;
                    }
                    _showMessage(
                      context,
                      value
                          ? 'Звуки и произношение включены'
                          : 'Звуки и произношение выключены',
                    );
                  },
                  secondary: const Icon(Icons.volume_up_outlined),
                  title: const Text('Звуки'),
                  subtitle: const Text(
                      'Управляет произношением в уроках и карточках'),
                ),
                SwitchListTile(
                  key: const Key('themeModeSwitch'),
                  contentPadding: EdgeInsets.zero,
                  value: session.progress.useDarkTheme,
                  onChanged: (value) async {
                    await session.updateThemeMode(value);
                    if (!context.mounted) {
                      return;
                    }
                    _showMessage(
                      context,
                      value ? 'Тёмная тема включена' : 'Светлая тема включена',
                    );
                  },
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Тёмная тема'),
                  subtitle: const Text('Меняет тему всего приложения'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.favorite, color: AppTheme.coral),
                  title: const Text('Жизни'),
                  subtitle: Text(
                    heartsAreFull
                        ? '${session.progress.hearts}/5 доступно · жизни уже полные'
                        : '${session.progress.hearts}/5 доступно · ${session.progress.gems} кристаллов',
                  ),
                  trailing: FilledButton.tonal(
                    key: const Key('restoreHeartsButton'),
                    onPressed: canRefillWithGems
                        ? () async {
                            final restored =
                                await session.restoreHeartsWithGems();
                            if (!context.mounted) {
                              return;
                            }
                            _showMessage(
                              context,
                              restored
                                  ? 'Жизни восстановлены'
                                  : 'Не удалось восстановить жизни',
                            );
                          }
                        : null,
                    child: Text(heartsAreFull ? 'Полные' : 'Кристаллы'),
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.replay_circle_filled_outlined),
                  title: const Text('Повторение'),
                  subtitle: const Text('Вернуть 1 жизнь и получить 3 опыта'),
                  trailing: IconButton(
                    tooltip: 'Начать повторение',
                    onPressed: heartsAreFull
                        ? () => _showMessage(
                              context,
                              'Жизни уже полные. Повторение доступно, когда жизнь потеряна.',
                            )
                        : () async {
                            await session.completeReviewPractice();
                            if (!context.mounted) {
                              return;
                            }
                            _showMessage(
                              context,
                              'Повторение завершено: +1 жизнь и +3 опыта',
                            );
                          },
                    icon: const Icon(Icons.play_arrow_rounded),
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.layers_outlined),
                  title: const Text('Выбранный уровень'),
                  subtitle: Text(session.progress.selectedLevel),
                  trailing: IconButton(
                    tooltip: 'Сменить уровень',
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AppRoutes.levels),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () async {
              await session.logout();
              if (!context.mounted) {
                return;
              }
              Navigator.of(context).pushNamedAndRemoveUntil(
                AppRoutes.login,
                (_) => false,
              );
            },
            icon: const Icon(Icons.logout),
            label: const Text('Выйти'),
          ),
        ],
      ),
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
