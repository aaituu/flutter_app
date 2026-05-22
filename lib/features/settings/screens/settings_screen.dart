import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/section_card.dart';
import '../../../features/auth/providers/session_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _practiceReminders = true;
  bool _soundEffects = true;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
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
                  contentPadding: EdgeInsets.zero,
                  value: _practiceReminders,
                  onChanged: (value) =>
                      setState(() => _practiceReminders = value),
                  secondary: const Icon(Icons.notifications_outlined),
                  title: const Text('Напоминания о практике'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _soundEffects,
                  onChanged: (value) => setState(() => _soundEffects = value),
                  secondary: const Icon(Icons.volume_up_outlined),
                  title: const Text('Звуки'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: session.progress.useDarkTheme,
                  onChanged: session.updateThemeMode,
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Тёмная тема'),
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
                    '${session.progress.hearts}/5 доступно · ${session.progress.gems} кристаллов',
                  ),
                  trailing: FilledButton.tonal(
                    onPressed:
                        session.progress.gems >= AppConstants.heartRefillGemCost
                            ? session.restoreHeartsWithGems
                            : null,
                    child: const Text('Кристаллы'),
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.replay_circle_filled_outlined),
                  title: const Text('Повторение'),
                  subtitle: const Text('Вернуть 1 жизнь и получить 3 опыта'),
                  trailing: IconButton(
                    tooltip: 'Начать повторение',
                    onPressed: session.completeReviewPractice,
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
}
