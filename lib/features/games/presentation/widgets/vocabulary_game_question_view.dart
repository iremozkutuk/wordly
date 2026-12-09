import 'package:flutter/material.dart';
import 'package:wordly/app/theme/text_styles.dart';

import '../../domain/vocabulary_game.dart';
import '../controllers/vocabulary_game_controller.dart';

class VocabularyGameQuestionView extends StatelessWidget {
  const VocabularyGameQuestionView({
    super.key,
    required this.controller,
    required this.turkish,
    required this.ink,
    required this.onNext,
  });

  final VocabularyGameController controller;
  final bool turkish;
  final Color ink;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final session = controller.session;
    final question = session.question;
    final secondsRemaining = session.secondsRemaining;
    String t(String tr, String en) => turkish ? tr : en;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: LinearProgressIndicator(
                value: (session.questionIndex + 1) / session.questionCount,
                minHeight: 8,
                borderRadius: BorderRadius.circular(8),
                color: const Color(0xFF9B80F9),
                backgroundColor: dark
                    ? const Color(0xFF493960)
                    : const Color(0xFFE6DEFF),
              ),
            ),
            const SizedBox(width: 14),
            Text(
              '${session.questionIndex + 1}/${session.questionCount}',
              style: TextStyle(
                color: ink,
                fontWeight: FontWeight.w700,
                fontFamily: AppTextStyles.pageTitle.fontFamily,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        if (session.game == VocabularyGame.quickWord) ...[
          Text(
            t('$secondsRemaining saniye', '$secondsRemaining seconds'),
            key: const ValueKey('game-timer'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: secondsRemaining <= 5
                  ? const Color(0xFFE1658C)
                  : const Color(0xFF9B80DB),
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
        ],
        Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF30283F) : Colors.white,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            children: [
              Text(
                session.game.subtitle(turkish),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: dark
                      ? const Color(0xFFBEB2D2)
                      : const Color(0xFF9586A6),
                  height: 1.4,
                  fontFamily: AppTextStyles.pageTitle.fontFamily,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                question.prompt,
                key: const ValueKey('game-question'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ink,
                  fontSize: session.game == VocabularyGame.pictureWord
                      ? 90
                      : 25,
                  fontWeight: FontWeight.w800,
                  height: 1.4,
                  fontFamily: AppTextStyles.pageTitle.fontFamily,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        if (controller.paused) ...[
          Text(
            t('Oyun duraklatıldı', 'Game paused'),
            textAlign: TextAlign.center,
            style: TextStyle(color: ink, fontSize: 20, fontFamily: AppTextStyles.pageTitle.fontFamily),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: controller.resume,
            child: Text(t('Devam et', 'Continue')),
          ),
        ] else if (session.game == VocabularyGame.wordHunt) ...[
          Text(
            session.hasChosenLetters
                ? session.chosenWord.split('').join(' ')
                : '· · ·',
            key: const ValueKey('game-letter-answer'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ink,
              fontSize: 26,
              letterSpacing: 3,
              fontWeight: FontWeight.w700,
              fontFamily: AppTextStyles.pageTitle.fontFamily,
            ),
          ),
          const SizedBox(height: 22),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 9,
            runSpacing: 9,
            children: [
              for (var index = 0; index < session.letters.length; index++)
                SizedBox(
                  width: 48,
                  height: 52,
                  child: OutlinedButton(
                    key: ValueKey('game-letter-$index'),
                    onPressed: session.revealed || session.isLetterChosen(index)
                        ? null
                        : () => controller.chooseLetter(index),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: dark
                          ? const Color(0xFF30283F)
                          : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      session.letters[index],
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        fontFamily: AppTextStyles.pageTitle.fontFamily,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (!session.revealed) ...[
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: !session.hasChosenLetters
                  ? null
                  : controller.eraseLetter,
              icon: const Icon(Icons.backspace_outlined),
              label: Text(t('Son harfi sil', 'Remove last letter')),
            ),
            FilledButton(
              onPressed: !session.canCheckWord
                  ? null
                  : () => controller.answer(session.chosenWord),
              child: Text(t('Kontrol et', 'Check answer')),
            ),
          ],
        ] else ...[
          for (final (index, answer) in question.options.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OutlinedButton(
                key: ValueKey('game-answer-$index'),
                onPressed: session.revealed
                    ? null
                    : () => controller.answer(answer),
                style: OutlinedButton.styleFrom(
                  foregroundColor: ink,
                  disabledForegroundColor: ink,
                  backgroundColor: session.revealed && answer == question.answer
                      ? (dark
                            ? const Color(0xFF234C40)
                            : const Color(0xFFE2F6EC))
                      : session.revealed && answer == session.selectedAnswer
                      ? (dark
                            ? const Color(0xFF62394A)
                            : const Color(0xFFFFE4ED))
                      : dark
                      ? const Color(0xFF30283F)
                      : Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),
                  side: BorderSide(
                    color: dark
                        ? const Color(0xFF574769)
                        : const Color(0xFFE7E0F4),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Text(
                  answer,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontFamily: AppTextStyles.pageTitle.fontFamily,
                  ),
                ),
              ),
            ),
        ],
        if (session.revealed) ...[
          const SizedBox(height: 14),
          Semantics(
            liveRegion: true,
            child: Text(
              session.selectedAnswer == null
                  ? t(
                      'Süre doldu! Doğru cevap: ${question.answer}',
                      'Time’s up! Correct answer: ${question.answer}',
                    )
                  : session.matchesAnswer(session.selectedAnswer)
                  ? t('Doğru cevap!', 'Correct!')
                  : t(
                      'Doğru cevap: ${question.answer}',
                      'Correct answer: ${question.answer}',
                    ),
              key: const ValueKey('game-feedback'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: ink,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                height: 1.4,
                fontFamily: AppTextStyles.pageTitle.fontFamily,
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            key: const ValueKey('next-game-question'),
            onPressed: controller.savingProgress ? null : onNext,
            child: Text(
              controller.savingProgress
                  ? t('Kaydediliyor…', 'Saving…')
                  : session.isLastQuestion
                  ? t('Sonuçları gör', 'See results')
                  : t('Sonraki kelime', 'Next word'),
            ),
          ),
        ],
      ],
    );
  }
}
