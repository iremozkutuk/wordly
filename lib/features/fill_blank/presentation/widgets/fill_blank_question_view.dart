import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../games/domain/vocabulary_game.dart';

class FillBlankQuestionView extends StatelessWidget {
  const FillBlankQuestionView({
    super.key,
    required this.question,
    required this.index,
    required this.total,
    required this.elapsed,
    required this.selected,
    required this.revealed,
    required this.turkish,
    required this.onAnswer,
    required this.onNext,
    required this.onSpeak,
  });

  final VocabularyQuestion question;
  final int index, total, elapsed;
  final String? selected;
  final bool revealed, turkish;
  final ValueChanged<String> onAnswer;
  final VoidCallback onNext, onSpeak;

  String t(String tr, String en) => turkish ? tr : en;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF21194D);
    const purple = Color(0xFF7745FF);
    final time =
        '${(elapsed ~/ 60).toString().padLeft(2, '0')}:${(elapsed % 60).toString().padLeft(2, '0')}';
    final hint = turkish && question.word.translation.isNotEmpty
        ? question.word.translation
        : t(
            'Kelimenin anlamı: ${question.word.turkish}',
            'Meaning in Turkish: ${question.word.turkish}',
          );
    return LayoutBuilder(
      builder: (context, viewport) {
        return SingleChildScrollView(
          key: const ValueKey('fill-blank-question-view'),
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(0, viewport.maxHeight - 26),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: const BoxDecoration(
                            color: Color(0xFFEEE7FF),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.timer_outlined,
                            color: purple,
                            size: 27,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              time,
                              key: const ValueKey('game-timer'),
                              style: const TextStyle(
                                color: Color(0xFF542DFA),
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: LinearProgressIndicator(
                              value: (index + 1) / total,
                              minHeight: 11,
                              backgroundColor: const Color(0xFFECE8FF),
                              color: const Color(0xFF986FFF),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${index + 1}/$total',
                          style: const TextStyle(
                            color: Color(0xFF8276C1),
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.fromLTRB(18, 22, 10, 22),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(23),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              question.prompt.replaceAll('_____', '________'),
                              key: const ValueKey('game-question'),
                              style: const TextStyle(
                                color: ink,
                                fontSize: 21,
                                fontWeight: FontWeight.w700,
                                height: 1.35,
                                letterSpacing: -.4,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            key: const ValueKey('speak-fill-blank'),
                            tooltip: t(
                              'Cümleyi dinle',
                              'Listen to the sentence',
                            ),
                            onPressed: onSpeak,
                            style: IconButton.styleFrom(
                              foregroundColor: purple,
                              backgroundColor: const Color(0xFFF1EAFF),
                            ),
                            icon: const Icon(Icons.volume_up_rounded, size: 26),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    for (final (optionIndex, answer)
                        in question.options.indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _option(optionIndex, answer),
                      ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF0EDFF), Color(0xFFEBEFFF)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.lightbulb_rounded,
                              color: Color(0xFFFFCC47),
                              size: 30,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t('İpucu', 'Hint'),
                                  style: const TextStyle(
                                    color: ink,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  hint,
                                  key: const ValueKey('fill-blank-hint'),
                                  style: const TextStyle(
                                    color: Color(0xFF9186C2),
                                    fontSize: 14,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (revealed)
                      Semantics(
                        liveRegion: true,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            selected == question.answer
                                ? t('Doğru cevap!', 'Correct!')
                                : t(
                                    'Doğru cevap: ${question.answer}',
                                    'Correct answer: ${question.answer}',
                                  ),
                            key: const ValueKey('game-feedback'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: selected == question.answer
                                  ? const Color(0xFF08A66C)
                                  : const Color(0xFFCB506D),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient: LinearGradient(
                        colors: revealed
                            ? const [Color(0xFF914EFF), Color(0xFF683BFF)]
                            : const [Color(0xFFD7CBF9), Color(0xFFC7B7F2)],
                      ),
                    ),
                    child: FilledButton(
                      key: const ValueKey('next-game-question'),
                      onPressed: revealed ? onNext : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        disabledBackgroundColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        disabledForegroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(58),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 16,
                        ),
                        textStyle: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                        ),
                        shape: const StadiumBorder(),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              index + 1 == total
                                  ? t('Sonuçları Gör', 'See Results')
                                  : t('Sonraki Soru', 'Next Question'),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Icon(Icons.arrow_forward_rounded, size: 23),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _option(int index, String answer) {
    final correct = revealed && answer == question.answer;
    final wrong = revealed && answer == selected && !correct;
    final color = correct
        ? const Color(0xFF00C77F)
        : wrong
        ? const Color(0xFFE56482)
        : const Color(0xFFD9D4F2);
    final marked = correct || wrong;
    return Semantics(
      selected: answer == selected,
      child: OutlinedButton(
        key: ValueKey('game-answer-$index'),
        onPressed: revealed ? null : () => onAnswer(answer),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          backgroundColor: correct
              ? const Color(0xFFF0FBF5)
              : wrong
              ? const Color(0xFFFFF0F4)
              : Colors.white,
          foregroundColor: const Color(0xFF21194D),
          disabledForegroundColor: correct
              ? const Color(0xFF078A5A)
              : const Color(0xFF21194D),
          side: BorderSide(
            color: marked ? color : const Color(0xFFF0EDF9),
            width: marked ? 1.7 : 1,
          ),
          shape: const StadiumBorder(),
        ),
        child: Row(
          children: [
            Icon(
              marked
                  ? correct
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 22,
              color: color,
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Text(
                answer,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: correct ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            if (marked) ...[
              const SizedBox(width: 8),
              Icon(
                correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
                color: color,
                size: 25,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
