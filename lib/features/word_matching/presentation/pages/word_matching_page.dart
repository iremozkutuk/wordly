import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../words/presentation/providers/word_catalog_providers.dart';
import '../providers/word_matching_providers.dart';
import '../widgets/word_matching_view.dart';

class WordMatchingPage extends ConsumerWidget {
  const WordMatchingPage({
    super.key,
    required this.learnerLevel,
    required this.turkish,
  });

  final String learnerLevel;
  final bool turkish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pairs = ref.watch(wordMatchingPairsProvider(learnerLevel));
    return Scaffold(
      key: const ValueKey('word-matching-page'),
      appBar: AppBar(
        leading: IconButton(
          key: const ValueKey('close-word-matching'),
          tooltip: turkish ? 'Geri' : 'Back',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        title: Text(turkish ? 'Kelime Eşleştirme' : 'Word Matching'),
      ),
      body: SafeArea(
        child: pairs.when(
          data: (pairs) => WordMatchingView(pairs: pairs, turkish: turkish),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: TextButton(
              onPressed: () {
                ref.invalidate(wordsProvider);
                ref.invalidate(wordMatchingPairsProvider(learnerLevel));
              },
              child: Text(turkish ? 'Tekrar dene' : 'Try again'),
            ),
          ),
        ),
      ),
    );
  }
}
