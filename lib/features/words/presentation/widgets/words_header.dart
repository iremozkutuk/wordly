import 'package:flutter/material.dart';
import 'package:wordly/app/theme/text_styles.dart';
import '../../../learning/domain/learning_state.dart';
import 'words_surface.dart';

class WordsHeader extends StatelessWidget {
  const WordsHeader({super.key, required this.learning});
  final LearningState learning;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final large = MediaQuery.textScalerOf(context).scale(16) > 23;
      final title = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            learning.text('Kelimeler', 'Words'),
            style: TextStyle(
              color: WordsPalette.ink,
              fontSize: 34,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.6,
              fontFamily: AppTextStyles.pageTitle.fontFamily,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            learning.text(
              'Merak ettiğin kelimeyi keşfet.',
              'Find your next discovery.',
            ),
            style:  TextStyle(
              color: WordsPalette.muted,
              fontSize: 14,
              height: 1.35,
              fontFamily: AppTextStyles.pageTitle.fontFamily,
            ),
          ),
        ],
      );
      if (large) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: title,
        );
      }
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 112),
        child: Row(
          children: [
            Expanded(child: title),
            SizedBox(
              width: constraints.maxWidth * .38,
              height: 112,
              child: OverflowBox(
                minWidth: 0,
                maxWidth: 184,
                minHeight: 0,
                maxHeight: 184,
                child: Image.asset(
                  'assets/images/words_flashcards.png',
                  width: 184,
                  height: 184,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
