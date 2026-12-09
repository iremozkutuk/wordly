import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:wordly/app/theme/text_styles.dart';
import 'home_word_chase.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../learning/domain/learning_state.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.learning, required this.today});
  final LearningState learning;
  final DateTime today;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          const Icon(
            Icons.auto_awesome_rounded,
            color: HomePalette.lilac,
            size: 34,
          ),
          const SizedBox(width: 10),
           Expanded(
            child: Text(
              'Wordly',
              style: TextStyle(
                color: HomePalette.white,
                fontSize: 29,
                fontWeight: FontWeight.w800,
                letterSpacing: -.9,
                fontFamily: AppTextStyles.pageTitle.fontFamily,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [HomePalette.deepPurple, HomePalette.violet],
              ),
              border: Border.all(
                color: HomePalette.lilac.withValues(alpha: .6),
              ),
              boxShadow: [
                BoxShadow(
                  color: HomePalette.lilac.withValues(alpha: .25),
                  blurRadius: 15,
                ),
              ],
            ),
            child: IconButton(
              tooltip: learning.text(
                'Profil ve ayarlar',
                'Profile and settings',
              ),
              onPressed: () => context.go('/settings'),
              icon: const Icon(
                CupertinoIcons.person,
                color: HomePalette.white,
                size: 24,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),
      LayoutBuilder(
        builder: (context, constraints) {
          final large =
              MediaQuery.textScalerOf(context).scale(16) > 21 ||
              constraints.maxWidth < 300;
          final headline = RichText(
            text: TextSpan(
              style: TextStyle(
                color: HomePalette.cardTop,
                fontSize: large ? 27 : 23,
                fontWeight: FontWeight.w600,
                letterSpacing: -.7,
                height: 1.25,
                fontFamily: AppTextStyles.pageTitle.fontFamily,
              ),
              children: [
                TextSpan(
                  text: learning.text(
                    'Küçük adımlar,\nbüyük bir ',
                    'Small steps,\na bigger ',
                  ),
                ),
                TextSpan(
                  text: learning.text('dünya.', 'world.'),
                  style:  TextStyle(
                    color: HomePalette.lilac,
                    fontWeight: FontWeight.w700,
                    fontFamily:AppTextStyles.pageTitle.fontFamily,
                  ),
                ),
              ],
            ),
            textScaler: MediaQuery.textScalerOf(context),
          );
          final date = Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: HomePalette.deepPurple.withValues(alpha: .92),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: HomePalette.lavender.withValues(alpha: .25),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  CupertinoIcons.calendar,
                  color: HomePalette.cardTop,
                  size: 17,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    DateFormat(
                      'd MMMM yyyy • EEEE',
                      learning.language,
                    ).format(today),
                    style:  TextStyle(
                      color: HomePalette.cardTop,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      fontFamily: AppTextStyles.pageTitle.fontFamily,
                    ),
                  ),
                ),
              ],
            ),
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              headline,
              const SizedBox(height: 4),
              HomeWordChase(language: learning.language),
              const SizedBox(height: 4),
              date,
              const SizedBox(height: 8),
            ],
          );
        },
      ),
    ],
  );
}
