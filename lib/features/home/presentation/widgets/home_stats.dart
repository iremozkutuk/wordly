import 'package:flutter/cupertino.dart';
import 'package:wordly/app/theme/text_styles.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../learning/domain/learning_state.dart';

class HomeStats extends StatelessWidget {
  const HomeStats({super.key, required this.learning, required this.today});
  final LearningState learning;
  final DateTime today;
  @override
  Widget build(BuildContext context) {
    final items = [
      (
        CupertinoIcons.flame,
        '${learning.streak(today)}',
        learning.text('Günlük Seri', 'Day Streak'),
        HomePalette.pink,
      ),
      (
        CupertinoIcons.book,
        '${learning.learned.length}',
        learning.text('Öğrenilen Kelime', 'Words Learned'),
        HomePalette.mint,
      ),
      (
        CupertinoIcons.star,
        '${learning.favorites.length}',
        learning.text('Favori Kelime', 'Favorites'),
        HomePalette.pink,
      ),
      (
        CupertinoIcons.chart_bar,
        learning.level,
        learning.text('Seviye', 'Level'),
        HomePalette.gold,
      ),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(27),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            HomePalette.violet,
            HomePalette.deepPurple,
            HomePalette.navy,
          ],
        ),
        border: Border.all(color: HomePalette.white.withValues(alpha: .5)),
        boxShadow: [
          BoxShadow(
            color: HomePalette.deepPurple.withValues(alpha: .2),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stacked =
              constraints.maxWidth < 290 ||
              MediaQuery.textScalerOf(context).scale(16) > 22;
          final width = stacked
              ? constraints.maxWidth / 2
              : constraints.maxWidth / 4;
          return Wrap(
            runSpacing: 20,
            children: items.indexed.map((entry) {
              final item = entry.$2;
              return SizedBox(
                width: width,
                child: Container(
                  decoration: BoxDecoration(
                    border: !stacked && entry.$1 > 0
                        ? Border(
                            left: BorderSide(
                              color: HomePalette.lavender.withValues(
                                alpha: .25,
                              ),
                            ),
                          )
                        : null,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Column(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: item.$4.withValues(alpha: .14),
                          border: Border.all(
                            color: item.$4.withValues(alpha: .18),
                          ),
                        ),
                        child: Icon(item.$1, color: item.$4, size: 23),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        item.$2,
                        style: const TextStyle(
                          color: HomePalette.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.$3,
                        textAlign: TextAlign.center,
                        style:  TextStyle(
                          color: HomePalette.cardTop,
                          fontSize: 9,
                          letterSpacing: 0,
                          height: 1.25,
                          fontFamily:AppTextStyles.pageTitle.fontFamily,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
