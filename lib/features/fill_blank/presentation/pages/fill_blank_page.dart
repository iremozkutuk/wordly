import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/fill_blank_providers.dart';
import '../../../learning/presentation/learning_controller.dart';
import '../../../games/domain/vocabulary_game.dart';
import '../../../games/presentation/vocabulary_game_screen.dart';
import '../widgets/fill_blank_view.dart';
import '../../../home/presentation/home_screen.dart'
    show pronunciationServiceProvider;
import '../../../words/presentation/providers/word_catalog_providers.dart';

class FillBlankPage extends ConsumerWidget {
  const FillBlankPage({
    super.key,
    required this.learnerLevel,
    required this.turkish,
  });

  final String learnerLevel;
  final bool turkish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final questions = ref.watch(fillBlankQuestionsProvider(learnerLevel));
    return Scaffold(
      key: const ValueKey('fill-blank-page'),
      backgroundColor: const Color(0xFFF8F6FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F6FF),
        surfaceTintColor: Colors.transparent,
        foregroundColor: const Color(0xFF21194D),
        centerTitle: true,
        leading: IconButton(
          key: const ValueKey('close-fill-blank'),
          tooltip: turkish ? 'Geri' : 'Back',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        title: Text(
          turkish ? 'Boşluk Doldurma' : 'Fill in the Blank',
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: questions.when(
          data: (questions) => FillBlankView(
            questions: questions,
            turkish: turkish,
            onStart: () {
              final learning = ref.read(learningProvider).requireValue;
              Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => VocabularyGameScreen(
                    game: VocabularyGame.fillBlank,
                    onSpeak: (sentence) =>
                        ref.read(pronunciationServiceProvider).speak(sentence),
                    level: 1,
                    words: learning.words,
                    learnerLevel: learnerLevel,
                    turkish: turkish,
                  ),
                ),
              );
            },
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: TextButton(
              onPressed: () {
                ref.invalidate(wordsProvider);
                ref.invalidate(fillBlankQuestionsProvider(learnerLevel));
              },
              child: Text(turkish ? 'Tekrar dene' : 'Try again'),
            ),
          ),
        ),
      ),
    );
  }
}
