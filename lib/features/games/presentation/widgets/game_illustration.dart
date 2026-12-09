import 'package:flutter/material.dart';

import '../../domain/vocabulary_game.dart';

class GameIllustration extends StatelessWidget {
  const GameIllustration({super.key, required this.game});
  final VocabularyGame game;
  @override
  Widget build(BuildContext context) {
    final (color, tint, icon) = switch (game) {
      VocabularyGame.matching => (
        const Color(0xFF6788F8),
        const Color(0xFFEEEBFF),
        Icons.extension_rounded,
      ),
      VocabularyGame.fillBlank => (
        const Color(0xFFA869ED),
        const Color(0xFFF1EAFF),
        Icons.short_text_rounded,
      ),
      VocabularyGame.wordHunt => (
        const Color(0xFFFFA346),
        const Color(0xFFFFF2E5),
        Icons.spellcheck_rounded,
      ),
      VocabularyGame.quickWord => (
        const Color(0xFFF268A0),
        const Color(0xFFFFEAF2),
        Icons.touch_app_rounded,
      ),
      VocabularyGame.pictureWord => (
        const Color(0xFF44BFC6),
        const Color(0xFFE3F8F7),
        Icons.landscape_rounded,
      ),
    };
    return Container(
      width: 70,
      height: 74,
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(19),
      ),
      alignment: Alignment.center,
      child: switch (game) {
        VocabularyGame.matching => SizedBox(
          width: 48,
          height: 48,
          child: GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            children: [
              for (final (index, tile) in [
                Icons.quiz_rounded,
                Icons.eco_rounded,
                Icons.music_note_rounded,
                Icons.extension_rounded,
              ].indexed)
                _tile(
                  tile,
                  [
                    color,
                    const Color(0xFF48C59A),
                    const Color(0xFF72A7F5),
                    const Color(0xFFC662ED),
                  ][index],
                  20,
                ),
            ],
          ),
        ),
        VocabularyGame.fillBlank => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _tile(
              Icons.more_horiz_rounded,
              const Color(0xFFB785F1),
              26,
              width: 39,
            ),
            const SizedBox(height: 5),
            _tile(
              Icons.play_arrow_rounded,
              const Color(0xFF9B5AEE),
              26,
              width: 39,
            ),
          ],
        ),
        VocabularyGame.wordHunt || VocabularyGame.quickWord => Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color.withValues(alpha: .3), width: 3),
          ),
          child: Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: .3), blurRadius: 9),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
        ),
        VocabularyGame.pictureWord => _tile(icon, color, 44, width: 46),
      },
    );
  }

  Widget _tile(IconData icon, Color color, double size, {double? width}) =>
      Container(
        width: width,
        height: width == null ? null : size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(color, Colors.white, .2)!, color],
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: .16),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          icon,
          color: Colors.white.withValues(alpha: .9),
          size: size - 5,
        ),
      );
}
