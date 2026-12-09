import 'package:flutter/material.dart';

import '../../../../app/theme/text_styles.dart';
import '../../domain/vocabulary_game.dart';
import '../../domain/vocabulary_game_session.dart';

class GameLevelSheet extends StatelessWidget {
  const GameLevelSheet({
    super.key,
    required this.game,
    required this.turkish,
    required this.unlockedLevel,
  });

  final VocabularyGame game;
  final bool turkish;
  final int unlockedLevel;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final pictureWord = game == VocabularyGame.pictureWord;
    final (ink, muted, accent, tile, stroke, gradient) = switch ((
      pictureWord,
      dark,
    )) {
      (true, true) => (
        const Color(0xFFEAFFFC),
        const Color(0xFFACD4D3),
        const Color(0xFF83E2DE),
        const Color(0xFF233D46),
        const Color(0xFF3B626A),
        const [Color(0xFF244C50), Color(0xFF29384D)],
      ),
      (true, false) => (
        const Color(0xFF193B43),
        const Color(0xFF415F68),
        const Color(0xFF14656C),
        const Color(0xFFEAF9F8),
        const Color(0xFFC6E6E6),
        const [Color(0xFFD8F5F2), Color(0xFFE7F2FE)],
      ),
      (false, true) => (
        const Color(0xFFFFF1F8),
        const Color(0xFFE3C6DB),
        const Color(0xFFFFACD0),
        const Color(0xFF412C43),
        const Color(0xFF6D4764),
        const [Color(0xFF533049), Color(0xFF342843)],
      ),
      (false, false) => (
        const Color(0xFF341D32),
        const Color(0xFF6D4A63),
        const Color(0xFF97245D),
        const Color(0xFFFFF2F8),
        const Color(0xFFF0D4E3),
        const [Color(0xFFFFE5F1), Color(0xFFF1E8FF)],
      ),
    };
    final lockedTile = dark ? const Color(0xFF322E3A) : const Color(0xFFF2EFF5);
    final lockedInk = dark ? const Color(0xFFB8AEBF) : const Color(0xFF6E6476);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: gradient,
                ),
                border: Border.all(color: stroke),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: tile,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      pictureWord
                          ? Icons.landscape_rounded
                          : Icons.bolt_rounded,
                      color: accent,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          game.title(turkish),
                          style: TextStyle(
                            color: ink,
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                            fontFamily: AppTextStyles.pageTitle.fontFamily,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          game.subtitle(turkish),
                          style: TextStyle(
                            color: muted,
                            fontSize: 14,
                            height: 1.35,
                            fontFamily: AppTextStyles.pageTitle.fontFamily,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              turkish ? 'Bir seviye seç' : 'Choose a level',
              style: TextStyle(
                color: ink,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                fontFamily: AppTextStyles.pageTitle.fontFamily,
              ),
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                const gap = 8.0;
                final numberSize = MediaQuery.textScalerOf(context).scale(20);
                final minTileWidth = (numberSize * 1.4 + 16).clamp(48.0, 96.0);
                final columns =
                    ((constraints.maxWidth + gap) / (minTileWidth + gap))
                        .floor()
                        .clamp(1, 5);
                final width =
                    (constraints.maxWidth - gap * (columns - 1)) / columns;

                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: List.generate(10, (index) {
                    final level = index + 1;
                    final locked = level > unlockedLevel;
                    final label = turkish ? 'Seviye $level' : 'Level $level';
                    return SizedBox(
                      width: width,
                      child: OutlinedButton(
                        key: ValueKey('game-level-$level'),
                        onPressed: locked
                            ? null
                            : () => Navigator.of(context).pop(level),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: accent,
                          backgroundColor: tile,
                          disabledForegroundColor: lockedInk,
                          disabledBackgroundColor: lockedTile,
                          minimumSize: const Size(0, 54),
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          side: BorderSide(color: locked ? lockedTile : stroke),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle:  TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            fontFamily: AppTextStyles.pageTitle.fontFamily,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$level',
                              semanticsLabel: locked
                                  ? (turkish
                                        ? '$label, kilitli'
                                        : '$label, locked')
                                  : label,
                            ),
                            if (locked)
                              const Icon(Icons.lock_rounded, size: 13)
                            else if (unlockedLevel < 10)
                              const SizedBox(height: 13),
                          ],
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
            if (unlockedLevel < 10) ...[
              const SizedBox(height: 12),
              Text(
                turkish
                    ? 'Sonraki seviyeyi açmak için en az %${VocabularyGameSession.unlockPercent} doğru cevap ver.'
                    : 'Get at least ${VocabularyGameSession.unlockPercent}% correct to unlock the next level.',
                style: TextStyle(
                  color: muted,
                  fontSize: 13,
                  fontFamily: AppTextStyles.pageTitle.fontFamily,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
