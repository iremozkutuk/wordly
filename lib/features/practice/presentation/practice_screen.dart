import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../learning/presentation/learning_status_view.dart';
import '../../home/presentation/home_screen.dart'
    show pronunciationServiceProvider;
import 'widgets/practice_surface.dart';
import '../../words/presentation/widgets/words_surface.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/page_frame.dart';
import '../../learning/domain/learning_state.dart';
import '../../learning/presentation/learning_controller.dart';
import '../../words/domain/word.dart';
import '../domain/practice_session.dart';
import 'practice_controller.dart';

class PracticeScreen extends ConsumerWidget {
  const PracticeScreen({super.key, required this.ids});
  final String ids;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final learningState = ref.watch(learningProvider);
    final learning = learningState.asData?.value;
    if (learning == null) {
      return LearningStatusView(state: learningState);
    }
    final state = ref.watch(practiceProvider(ids));
    final controller = ref.read(practiceProvider(ids).notifier);
    final session = state.session;
    final text = learning.text;
    final quiz = session.stage == PracticeStage.quiz;
    final results =
        session.stage == PracticeStage.summary ||
        session.stage == PracticeStage.quizSummary;
    if (session.stage == PracticeStage.cards && session.deck.isNotEmpty) {
      return _PracticeCardsPage(
        learning: learning,
        state: state,
        controller: controller,
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(text('Kelime pratiği', 'Word practice'))),
      body: PageFrame(
        key: ValueKey('${session.stage.name}-${session.index}'),
        title: results
            ? text('Tur tamamlandı!', 'Round complete!')
            : quiz
            ? text('Kendini test et', 'Test yourself')
            : text('Bir kelime, bir adım.', 'One word, one step.'),
        subtitle: results
            ? text(
                'Bu turdaki sonuçların aşağıda.',
                'Here are the results from this round.',
              )
            : quiz
            ? text(
                'Türkçe anlamını seçeneklerden bul.',
                'Choose the Turkish meaning.',
              )
            : text(
                'Anlamı görmek için karta dokun.',
                'Tap the card to reveal the meaning.',
              ),
        children: [
          if (state.error != null)
            Panel(
              child: Text(
                state.error == 'options'
                    ? text(
                        'Test için farklı anlamlara sahip en az iki kelime gerekli.',
                        'The quiz needs at least two words with different meanings.',
                      )
                    : text(
                        'Sonucun kaydedilemedi. Yeniden dene; bu kelime atlanmadı.',
                        'Could not save your result. Try again; this word has not been skipped.',
                      ),
              ),
            ),
          if (session.deck.isEmpty) ...[
            Panel(
              child: Text(
                text(
                  'Pratik yapacak kelime bulunamadı.',
                  'No words available for practice.',
                ),
              ),
            ),
            _DoneButton(learning: learning),
          ] else if (quiz) ...[
            _RoundProgress(
              current: session.index + 1,
              total: session.questions.length,
            ),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session.question!.word.level,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    session.question!.word.english,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(session.question!.word.pronunciation),
                ],
              ),
            ),
            ...session.question!.options.indexed.map(
              (option) => _AnswerButton(
                label: option.$2,
                letter: String.fromCharCode(65 + option.$1),
                selected: session.selectedAnswer == option.$2,
                correct:
                    session.selectedAnswer != null &&
                    option.$2 == session.question!.word.turkish,
                revealed: session.selectedAnswer != null,
                enabled: !state.saving && session.selectedAnswer == null,
                onPressed: () => controller.answer(option.$2),
              ),
            ),
            if (session.selectedAnswer != null) ...[
              Semantics(
                liveRegion: true,
                child: Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.selectedAnswer == session.question!.word.turkish
                            ? text('Doğru cevap!', 'Correct!')
                            : text(
                                'Doğru cevap: ${session.question!.word.turkish}',
                                'Correct answer: ${session.question!.word.turkish}',
                              ),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      Text(session.question!.word.example),
                      const SizedBox(height: 8),
                      Text(session.question!.word.translation),
                    ],
                  ),
                ),
              ),
              FilledButton(
                key: const ValueKey('next-question'),
                onPressed: controller.nextQuestion,
                child: Text(
                  session.index + 1 == session.questions.length
                      ? text('Sonuçları gör', 'See results')
                      : text('Sonraki kelime', 'Next word'),
                ),
              ),
            ],
          ] else if (results) ...[
            Icon(
              session.pending.isEmpty
                  ? Icons.celebration_outlined
                  : Icons.auto_awesome_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            _ResultWords(
              title: session.stage == PracticeStage.summary
                  ? text('Öğrendiklerin', 'Words you learned')
                  : text('Doğru cevapladıkların', 'Correct answers'),
              words: session.stage == PracticeStage.summary
                  ? session.learned
                  : session.correct,
              emptyText: text('Bu turda henüz yok.', 'None in this round.'),
            ),
            _ResultWords(
              title: text('Tekrar etmen gerekenler', 'Words to practise again'),
              words: session.pending,
              emptyText: text(
                'Harika! Tekrar edilecek kelime kalmadı.',
                'Great! No words left to review.',
              ),
            ),
            if (session.pending.isNotEmpty)
              FilledButton.icon(
                key: const ValueKey('repeat-words'),
                onPressed: controller.startQuiz,
                icon: const Icon(Icons.replay_rounded),
                label: Text(
                  session.stage == PracticeStage.summary
                      ? text(
                          'Öğrenemediklerimi tekrar et',
                          'Practise unfamiliar words',
                        )
                      : text('Yanlışları tekrar et', 'Retry incorrect answers'),
                ),
              ),
            OutlinedButton(
              onPressed: controller.restart,
              child: Text(text('Kartları baştan çalış', 'Restart flashcards')),
            ),
            _DoneButton(learning: learning),
          ],
          if (state.saving)
            const Center(
              child: SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
    );
  }
}

class _PracticeCardsPage extends StatelessWidget {
  const _PracticeCardsPage({
    required this.learning,
    required this.state,
    required this.controller,
  });
  final LearningState learning;
  final PracticeState state;
  final PracticeController controller;

  @override
  Widget build(BuildContext context) {
    final text = learning.text;
    final session = state.session;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F6FF),
        body: PracticeBackground(
          child: SafeArea(
            bottom: false,
            child: ListView(
              key: ValueKey('practice-cards-${session.index}'),
              padding: const EdgeInsets.fromLTRB(24, 7, 24, 24),
              children: [
                Row(
                  children: [
                    PracticeIconButton(
                      icon: Icons.chevron_left_rounded,
                      tooltip: text('Geri', 'Back'),
                      onPressed: () => context.canPop()
                          ? context.pop()
                          : context.go('/words'),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Text(
                        text('Kelime pratiği', 'Word practice'),
                        style: const TextStyle(
                          color: WordsPalette.ink,
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -.8,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    PracticeIconButton(
                      icon: Icons.bar_chart_rounded,
                      tooltip: text('İlerlemem', 'My progress'),
                      color: const Color(0xFF9461DC),
                      onPressed: () => context.push('/progress'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                PracticeHero(
                  eyebrow: text('BİR KELİME, BİR ADIM.', 'ONE WORD, ONE STEP.'),
                  title: text(
                    'Anlamı görmek\niçin karta dokun.',
                    'Tap the card to\nreveal the meaning.',
                  ),
                ),
                const SizedBox(height: 16),
                _RoundProgress(
                  current: session.index + 1,
                  total: session.deck.length,
                ),
                if (state.error != null) ...[
                  const SizedBox(height: 12),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      text(
                        'Sonucun kaydedilemedi. Yeniden dene; bu kelime atlanmadı.',
                        'Could not save your result. Try again; this word has not been skipped.',
                      ),
                      style: const TextStyle(color: Color(0xFFA52C54)),
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                _SwipeWordCard(
                  key: ValueKey(session.currentWord!.id),
                  word: session.currentWord!,
                  learning: learning,
                  enabled: !state.saving,
                  onClassify: controller.classify,
                ),
                const SizedBox(height: 22),
                PracticeActionButton(
                  key: const ValueKey('mark-learned'),
                  primary: true,
                  icon: Icons.arrow_forward_rounded,
                  label: state.saving
                      ? text('Kaydediliyor…', 'Saving…')
                      : text('Öğrendim · Sağa kaydır', 'Learned · Swipe right'),
                  onPressed: state.saving
                      ? null
                      : () => controller.classify(true),
                ),
                const SizedBox(height: 16),
                PracticeActionButton(
                  key: const ValueKey('mark-review'),
                  primary: false,
                  icon: Icons.arrow_back_rounded,
                  label: text(
                    'Tekrar etmeliyim · Sola kaydır',
                    'Needs practice · Swipe left',
                  ),
                  onPressed: state.saving
                      ? null
                      : () => controller.classify(false),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundProgress extends StatelessWidget {
  const _RoundProgress({required this.current, required this.total});
  final int current, total;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Text(
            '$current',
            style: const TextStyle(
              color: Color(0xFF9760E7),
              fontSize: 21,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            ' / $total',
            style: const TextStyle(color: Color(0xFF85809A), fontSize: 16),
          ),
          const Spacer(),
          Text(
            '${((current - 1) / total * 100).floor()}%',
            style: const TextStyle(color: Color(0xFF9590A8), fontSize: 14),
          ),
        ],
      ),
      const SizedBox(height: 8),
      LinearProgressIndicator(
        value: (current - 1) / total,
        minHeight: 9,
        color: const Color(0xFFA16BFA),
        backgroundColor: const Color(0xFFE0DDF0),
        borderRadius: BorderRadius.circular(20),
      ),
    ],
  );
}

class _SwipeWordCard extends ConsumerStatefulWidget {
  const _SwipeWordCard({
    super.key,
    required this.word,
    required this.learning,
    required this.enabled,
    required this.onClassify,
  });
  final Word word;
  final LearningState learning;
  final bool enabled;
  final ValueChanged<bool> onClassify;
  @override
  ConsumerState<_SwipeWordCard> createState() => _SwipeWordCardState();
}

class _SwipeWordCardState extends ConsumerState<_SwipeWordCard> {
  bool revealed = false;
  bool dragging = false;
  double offset = 0;
  @override
  Widget build(BuildContext context) {
    final text = widget.learning.text;
    void reveal() {
      if (widget.enabled) {
        setState(() => revealed = !revealed);
      }
    }

    return Semantics(
      button: true,
      label: text(
        'Kelime kartı: ${widget.word.english}',
        'Word card: ${widget.word.english}',
      ),
      onTap: widget.enabled ? reveal : null,
      child: GestureDetector(
        key: const ValueKey('practice-card'),
        onTap: widget.enabled ? reveal : null,
        onHorizontalDragUpdate: widget.enabled
            ? (details) => setState(() {
                dragging = true;
                offset = (offset + details.delta.dx).clamp(-160, 160);
              })
            : null,
        onHorizontalDragCancel: () => setState(() {
          dragging = false;
          offset = 0;
        }),
        onHorizontalDragEnd: widget.enabled
            ? (details) {
                final velocity = details.primaryVelocity ?? 0;
                final distance = offset;
                setState(() {
                  dragging = false;
                  offset = 0;
                });
                if (distance.abs() >= 70 || velocity.abs() >= 600) {
                  widget.onClassify(
                    distance.abs() >= 70 ? distance > 0 : velocity > 0,
                  );
                }
              }
            : null,
        child: AnimatedContainer(
          duration: dragging
              ? Duration.zero
              : const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          transformAlignment: Alignment.center,
          transform: Matrix4.translationValues(offset, 0, 0)
            ..rotateZ(offset / 1800),
          child: PracticeWordCard(
            word: widget.word,
            revealed: revealed,
            favorite: widget.learning.favorites.contains(widget.word.id),
            category: widget.learning.categoryLabel(widget.word.category),
            hint: offset.abs() < 20
                ? text('Anlamı görmek için dokun', 'Tap to reveal the meaning')
                : offset > 0
                ? text('Öğrendim →', 'Learned →')
                : text('← Tekrar etmeliyim', '← Needs practice'),
            hideHint: text(
              'Kelimeye dönmek için dokun',
              'Tap to return to the word',
            ),
            speakTooltip: text('Telaffuzu dinle', 'Listen to pronunciation'),
            favoriteTooltip: text('Favori', 'Favorite'),
            onReveal: reveal,
            onSpeak: () => runAction(
              context,
              () => ref
                  .read(pronunciationServiceProvider)
                  .speak(widget.word.english),
            ),
            onFavorite: () => runAction(
              context,
              () =>
                  ref.read(learningProvider.notifier).favorite(widget.word.id),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnswerButton extends StatelessWidget {
  const _AnswerButton({
    required this.label,
    required this.letter,
    required this.selected,
    required this.correct,
    required this.revealed,
    required this.enabled,
    required this.onPressed,
  });
  final String label, letter;
  final bool selected, correct, revealed, enabled;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final success = theme.brightness == Brightness.dark
        ? AppColors.successDark
        : AppColors.success;
    final wrong = revealed && selected && !correct;
    final color = correct
        ? success
        : wrong
        ? theme.colorScheme.error
        : theme.colorScheme.onSurface;
    final background = correct
        ? success.withValues(alpha: 0.12)
        : wrong
        ? theme.colorScheme.errorContainer
        : theme.colorScheme.surface;
    return OutlinedButton(
      onPressed: enabled ? onPressed : null,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.all(18),
        alignment: Alignment.centerLeft,
        backgroundColor: background,
        disabledBackgroundColor: background,
        foregroundColor: color,
        disabledForegroundColor: color,
        side: BorderSide(
          color: correct || wrong ? color : theme.colorScheme.outlineVariant,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      child: Row(
        children: [
          Text(letter),
          const SizedBox(width: 16),
          Expanded(child: Text(label)),
          if (correct || wrong) ...[
            const SizedBox(width: 8),
            Icon(correct ? Icons.check_circle_outline : Icons.cancel_outlined),
          ],
        ],
      ),
    );
  }
}

class _ResultWords extends StatelessWidget {
  const _ResultWords({
    required this.title,
    required this.words,
    required this.emptyText,
  });
  final String title, emptyText;
  final List<Word> words;
  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$title (${words.length})',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        if (words.isEmpty) Text(emptyText),
        ...words.map(
          (word) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  word.english,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(word.turkish),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _DoneButton extends StatelessWidget {
  const _DoneButton({required this.learning});
  final LearningState learning;
  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/words');
      }
    },
    child: Text(learning.text('Kelimelere dön', 'Back to words')),
  );
}
