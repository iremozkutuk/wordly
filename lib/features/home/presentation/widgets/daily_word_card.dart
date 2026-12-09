import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:wordly/app/theme/text_styles.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../learning/domain/learning_state.dart';
import '../../../words/domain/word.dart';

class DailyWordCard extends StatelessWidget {
  const DailyWordCard({
    super.key,
    required this.word,
    required this.learning,
    required this.onFavorite,
    required this.onLearn,
    required this.onSpeak,
    this.busy = false,
  });
  final Word word;
  final LearningState learning;
  final VoidCallback onFavorite, onLearn, onSpeak;
  final bool busy;
  @override
  Widget build(BuildContext context) {
    final learned = learning.learned.containsKey(word.id);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            HomePalette.cardTop,
            HomePalette.cardBottom,
            HomePalette.cardTop,
          ],
        ),
        border: Border.all(
          color: HomePalette.white.withValues(alpha: .88),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: HomePalette.violet.withValues(alpha: .2),
            blurRadius: 26,
            offset: const Offset(0, 14),
          ),
          BoxShadow(
            color: HomePalette.white.withValues(alpha: .25),
            blurRadius: 0,
            spreadRadius: 3,
            offset: const Offset(-3, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.only(right: 9),
                    decoration: BoxDecoration(
                      color: HomePalette.lilac.withValues(alpha: .3),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [HomePalette.lilac, HomePalette.violet],
                            ),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Text(
                            word.level,
                            style: const TextStyle(
                              color: HomePalette.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                                  fontFamily: 'oldstandard',

                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            learning.text('GÜNÜN KELİMESİ', 'WORD OF THE DAY'),
                            style:  TextStyle(
                              color: HomePalette.ink,
                              fontSize: 9,
                              letterSpacing: .3,
                              fontWeight: FontWeight.w600,
                                  fontFamily: AppTextStyles.pageTitle.fontFamily,

                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Icon(
                          Icons.auto_awesome,
                          color: HomePalette.violet,
                          size: 13,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                key: const ValueKey('home-speak'),
                constraints: const BoxConstraints.tightFor(
                  width: 40,
                  height: 40,
                ),
                tooltip: learning.text(
                  'Telaffuzu dinle',
                  'Listen to pronunciation',
                ),
                onPressed: onSpeak,
                style: IconButton.styleFrom(
                  backgroundColor: HomePalette.white.withValues(alpha: .65),
                  foregroundColor: HomePalette.ink,
                ),
                icon: const Icon(CupertinoIcons.speaker_2, size: 22),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final accessible =
                  constraints.maxWidth < 270 ||
                  MediaQuery.textScalerOf(context).scale(16) > 22;
              final wordContent = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    word.english,
                    style: TextStyle(
                      color: HomePalette.ink,
                      fontSize: word.english.length > 10 ? 34 : 43,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.7,
                      height: 1.05,
                      fontFamily: AppTextStyles.pageTitle.fontFamily,
                    ),
                  ),
                  if (word.pronunciation.isNotEmpty) ...[
                    const SizedBox(height: 9),
                    Text(
                      word.pronunciation,
                      style:  TextStyle(
                        color: HomePalette.muted,
                        fontSize: 18,
                        height: 1.2,
                        fontFamily: AppTextStyles.pageTitle.fontFamily,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '🇹🇷',
                        style: TextStyle(fontSize: 22, height: 1.2),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          word.turkish,
                          style: const TextStyle(
                            color: HomePalette.ink,
                            fontSize: 23,
                            height: 1.2,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
              final illustration = Image.asset(
                'assets/images/home_books.png',
                excludeFromSemantics: true,
                fit: BoxFit.contain,
              );
              if (accessible) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    wordContent,
                    SizedBox(
                      height: 130,
                      width: double.infinity,
                      child: illustration,
                    ),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: wordContent),
                  const SizedBox(width: 4),
                  SizedBox(
                    width: constraints.maxWidth * .45,
                    height: 120,
                    child: illustration,
                  ),
                ],
              );
            },
          ),
          if (word.example.isNotEmpty) ...[
            const SizedBox(height: 12),
            Divider(
              color: HomePalette.violet.withValues(alpha: .35),
              height: 1,
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: HomePalette.lilac.withValues(alpha: .17),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: HomePalette.lilac.withValues(alpha: .5),
                    ),
                    child: const Icon(
                      Icons.format_quote_rounded,
                      color: HomePalette.violet,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          word.example,
                          style:  TextStyle(
                            color: HomePalette.ink,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                            fontFamily: AppTextStyles.pageTitle.fontFamily,
                          ),
                        ),
                        if (word.translation.isNotEmpty) ...[
                          const SizedBox(height: 5),
                          Text(
                            word.translation,
                            style: const TextStyle(
                              color: HomePalette.muted,
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: HomePalette.lilac.withValues(alpha: .55),
                    width: 1.5,
                  ),
                ),
                child: IconButton(
                  tooltip: learning.text('Favori', 'Favorite'),
                  onPressed: busy ? null : onFavorite,
                  padding: const EdgeInsets.all(10),
                  icon: Icon(
                    learning.favorites.contains(word.id)
                        ? CupertinoIcons.heart_fill
                        : CupertinoIcons.heart,
                    color: HomePalette.ink,
                    size: 25,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        HomePalette.violet,
                        HomePalette.violet,
                        HomePalette.pink,
                      ],
                      stops: [0, .28, 1],
                    ),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: HomePalette.violet.withValues(alpha: .25),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: FilledButton(
                    key: const ValueKey('home-learn'),
                    onPressed: learned || busy ? null : onLearn,
                    style: FilledButton.styleFrom(
                      backgroundColor: HomePalette.white.withValues(alpha: 0),
                      disabledBackgroundColor: HomePalette.white.withValues(
                        alpha: .1,
                      ),
                      foregroundColor: HomePalette.white,
                      disabledForegroundColor: HomePalette.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      shape: const StadiumBorder(),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          learned ? Icons.check_rounded : Icons.auto_awesome,
                          size: 20,
                        ),
                        const SizedBox(width: 9),
                        Flexible(
                          child: Text(
                            busy
                                ? learning.text('Kaydediliyor…', 'Saving…')
                                : learned
                                ? learning.text('Öğrenildi', 'Learned')
                                : learning.text('Devam Et', 'Continue'),
                            style:  TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              fontFamily: AppTextStyles.pageTitle.fontFamily,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(CupertinoIcons.chevron_right, size: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
