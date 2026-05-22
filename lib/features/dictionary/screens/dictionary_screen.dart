import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/vocabulary_word.dart';
import '../../../features/auth/providers/session_provider.dart';
import '../providers/dictionary_provider.dart';

class DictionaryScreen extends StatelessWidget {
  const DictionaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DictionaryProvider(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Словарь')),
        body: Consumer2<DictionaryProvider, SessionProvider>(
          builder: (context, dictionary, session, _) {
            final words =
                session.repository.learningRepository.vocabulary.where(
              (word) {
                final matchesLevel =
                    dictionary.level == 'Все' || word.level == dictionary.level;
                final query = dictionary.query.trim().toLowerCase();
                final matchesQuery = query.isEmpty ||
                    word.english.toLowerCase().contains(query) ||
                    word.translation.toLowerCase().contains(query) ||
                    word.topic.toLowerCase().contains(query);
                return matchesLevel && matchesQuery;
              },
            ).toList();

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                  child: Column(
                    children: [
                      TextField(
                        key: const Key('dictionarySearch'),
                        onChanged: dictionary.updateQuery,
                        decoration: const InputDecoration(
                          hintText: 'Искать слова, переводы, темы',
                          prefixIcon: Icon(Icons.search),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: dictionary.level,
                        decoration: const InputDecoration(
                          labelText: 'Фильтр уровня',
                          prefixIcon: Icon(Icons.filter_alt_outlined),
                        ),
                        items: ['Все', ...AppConstants.levels]
                            .map(
                              (level) => DropdownMenuItem(
                                value: level,
                                child: Text(level),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            dictionary.updateLevel(value ?? 'Все'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
                    itemCount: words.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final word = words[index];
                      final favorite =
                          session.progress.favoriteWordIds.contains(word.id);
                      return _DictionaryTile(
                        word: word,
                        favorite: favorite,
                        onFavorite: () => session.toggleFavoriteWord(word.id),
                        onTap: () => _showWordDetails(context, word),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _showWordDetails(BuildContext context, VocabularyWord word) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final session = context.watch<SessionProvider>();
        final favorite = session.progress.favoriteWordIds.contains(word.id);
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 6, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      word.english,
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: () => session.toggleFavoriteWord(word.id),
                    icon: Icon(
                      favorite ? Icons.star : Icons.star_border,
                    ),
                  ),
                ],
              ),
              Text(word.transcription),
              const SizedBox(height: 14),
              Chip(
                  label: Text(
                      '${word.level} · ${word.topic} · ${word.difficulty}')),
              const SizedBox(height: 14),
              Text(
                word.translation,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              Text(word.example),
            ],
          ),
        );
      },
    );
  }
}

class _DictionaryTile extends StatelessWidget {
  const _DictionaryTile({
    required this.word,
    required this.favorite,
    required this.onFavorite,
    required this.onTap,
  });

  final VocabularyWord word;
  final bool favorite;
  final VoidCallback onFavorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      tileColor: Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      leading: CircleAvatar(
        backgroundColor: AppTheme.primaryGreen.withValues(alpha: 0.12),
        foregroundColor: AppTheme.primaryGreen,
        child: Text(word.level),
      ),
      title: Text(
        word.english,
        style: const TextStyle(fontWeight: FontWeight.w900),
      ),
      subtitle: Text('${word.translation} · ${word.topic}'),
      trailing: IconButton(
        tooltip: favorite ? 'Убрать из избранного' : 'Сохранить слово',
        onPressed: onFavorite,
        icon: Icon(
          favorite ? Icons.star : Icons.star_border,
          color: favorite ? Colors.amber.shade700 : Colors.grey,
        ),
      ),
    );
  }
}
