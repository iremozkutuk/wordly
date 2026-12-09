import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:wordly/app/theme/text_styles.dart';

class WordMatchingSuccess extends StatelessWidget {
  const WordMatchingSuccess({
    super.key,
    required this.turkish,
    required this.time,
    required this.correct,
    required this.total,
    required this.onNext,
  });

  final bool turkish;
  final String time;
  final int correct, total;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF21194D);
    const muted = Color(0xFF8B80BF);
    final largeText = MediaQuery.textScalerOf(context).scale(16) > 23;
    return LayoutBuilder(
      builder: (context, viewport) {
        final heroHeight = (viewport.maxHeight * .48).clamp(210.0, 390.0);
        final stats = [
          _stat(
            Icons.timer_outlined,
            turkish ? 'Süre' : 'Time',
            time,
            const Color(0xFF7945FF),
            const Color(0xFFF0E9FF),
            const ValueKey('matching-timer'),
          ),
          _stat(
            Icons.check_circle_rounded,
            turkish ? 'Doğru' : 'Correct',
            '$correct/$total',
            const Color(0xFF06C58C),
            const Color(0xFFE5FAF3),
            const ValueKey('matching-score'),
          ),
        ];
        return SingleChildScrollView(
          key: const ValueKey('word-matching-success'),
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(0, viewport.maxHeight - 28),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  children: [
                    Image.asset(
                      'assets/images/word_matching_success.png',
                      height: heroHeight,
                      width: double.infinity,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    ),
                    const SizedBox(height: 12),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        turkish ? 'Harika! 🎉' : 'Amazing! 🎉',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: ink,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.8,
                          fontFamily: AppTextStyles.pageTitle.fontFamily,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      turkish
                          ? 'Tüm eşleşmeleri doğru yaptın.'
                          : 'You matched every word correctly.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: muted,
                        fontSize: 17,
                        height: 1.5,
                        fontFamily: AppTextStyles.pageTitle.fontFamily,
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 28),
                  child: largeText
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            stats[0],
                            const SizedBox(height: 12),
                            stats[1],
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(child: stats[0]),
                            const SizedBox(width: 14),
                            Expanded(child: stats[1]),
                          ],
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 28),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF9256FF), Color(0xFF693AFF)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF8450FF).withValues(alpha: .2),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: FilledButton(
                      key: const ValueKey('next-matching-level'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        shadowColor: Colors.transparent,
                        minimumSize: const Size.fromHeight(60),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 16,
                        ),
                        textStyle: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          fontFamily: AppTextStyles.pageTitle.fontFamily,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      onPressed: onNext,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              turkish ? 'Sonraki Seviye' : 'Next Level',
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Icon(Icons.arrow_forward_rounded, size: 22),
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

  Widget _stat(
    IconData icon,
    String label,
    String value,
    Color color,
    Color tint,
    Key valueKey,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Color(0xFF8B80BF),
                    fontSize: 15,
                    fontFamily: AppTextStyles.pageTitle.fontFamily,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  key: valueKey,
                  style:  TextStyle(
                    color: Color(0xFF21194D),
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    fontFamily: AppTextStyles.pageTitle.fontFamily,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
