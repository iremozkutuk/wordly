import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/extensions/date_extensions.dart';
import '../../../core/services/platform_providers.dart';
import '../../words/domain/word.dart';
import '../../words/presentation/providers/word_catalog_providers.dart';
import '../data/local_database.dart';
import '../domain/learning_repository.dart';
import '../domain/learning_state.dart';

final learningRepositoryProvider = FutureProvider<LearningRepository>((
  ref,
) async {
  final repository = await LocalDatabase.open();
  ref.onDispose(() {
    unawaited(repository.db.close());
  });
  return repository;
}, retry: (_, _) => null);
final learningProvider =
    AsyncNotifierProvider<LearningController, LearningState>(
      LearningController.new,
      retry: (_, _) => null,
    );

class LearningController extends AsyncNotifier<LearningState> {
  Future<void> _pending = Future.value();
  Future<void> _mutate(Future<void> Function() action) {
    final operation = _pending.then((_) => action());
    _pending = operation.catchError((Object _) {});
    return operation;
  }

  @override
  Future<LearningState> build() async {
    final repository = ref.watch(learningRepositoryProvider.future);
    final words = ref.watch(wordsProvider.future);
    return _load(await repository, await words);
  }

  Future<LearningState> _load(
    LearningRepository repository,
    List<Word> words,
  ) async {
    return LearningState(
      words: words,
      settings: await repository.settings(),
      favorites: await repository.favorites(),
      learned: await repository.learned(),
    );
  }

  Future<void> _reload() async {
    final repository = await ref.read(learningRepositoryProvider.future);
    final words = await ref.read(wordsProvider.future);
    final updated = await _load(repository, words);
    if (ref.mounted) {
      state = AsyncData(updated);
    }
  }

  Future<void> setting(String key, String value) => _mutate(() async {
    if (key == 'notifications' ||
        key == 'notificationTime' ||
        key == 'language') {
      await ref.read(notificationServiceProvider).configure({
        ...(await future).settings,
        key: value,
      }, requestPermission: key == 'notifications' && value == 'true');
    }
    await (await ref.read(
      learningRepositoryProvider.future,
    )).setSetting(key, value);
    await _reload();
  });

  Future<void> favorite(String id) => _mutate(() async {
    final current = await future;
    await (await ref.read(
      learningRepositoryProvider.future,
    )).setFavorite(id, !current.favorites.contains(id));
    await _reload();
  });

  Future<void> completeQuickWordLevel(int level) => _mutate(() async {
    final current = await future;
    if (level != current.quickWordUnlockedLevel || level >= 10) return;
    await (await ref.read(
      learningRepositoryProvider.future,
    )).setSetting(LearningState.quickWordProgressKey, (level + 1).toString());
    await _reload();
  });

  Future<void> learn(String id) => _mutate(() async {
    await (await ref.read(
      learningRepositoryProvider.future,
    )).markLearned(id, DateTime.now().dateKey);
    await _reload();
  });
}
