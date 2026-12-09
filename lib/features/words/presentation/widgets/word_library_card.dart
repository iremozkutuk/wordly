import 'package:flutter/material.dart';
import '../../domain/word.dart';
import 'words_surface.dart';

class WordLibraryCard extends StatelessWidget {
  const WordLibraryCard({
    super.key,
    required this.word,
    required this.learned,
    required this.favorite,
    required this.favoriteTooltip,
    required this.onFavorite,
    required this.onTap,
    required this.colorIndex,
  });
  final Word word;
  final String favoriteTooltip;
  final bool learned, favorite;
  final VoidCallback onFavorite, onTap;
  final int colorIndex;

  @override
  Widget build(BuildContext context) {
    const accents = [
      Color(0xFF8538FF),
      Color(0xFF00AF99),
      Color(0xFFDC4BE8),
      Color(0xFF277BFF),
      Color(0xFFFF8C35),
    ];
    const icons = [
      Icons.translate_rounded,
      Icons.eco_outlined,
      Icons.auto_awesome_rounded,
      Icons.bar_chart_rounded,
      Icons.menu_book_rounded,
    ];
    final accent = accents[colorIndex % accents.length];
    return LibrarySurface(
      accent: Color.lerp(Colors.white, accent, .18)!,
      radius: 20,
      waves: true,
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          minTileHeight: 56,
          minVerticalPadding: 0,
          dense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 4,
          ),
          leading: Container(
            width: 42,
            height: 44,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              learned ? Icons.check_rounded : icons[colorIndex % icons.length],
              color: accent,
              size: 26,
            ),
          ),
          title: Text(
            word.english,
            style: const TextStyle(
              color: WordsPalette.ink,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: -.5,
            ),
          ),
          subtitle: Text(
            '${word.turkish} · ${word.level}',
            style: const TextStyle(color: WordsPalette.muted, fontSize: 13),
          ),
          trailing: IconButton(
            tooltip: favoriteTooltip,
            style: IconButton.styleFrom(
              foregroundColor: favorite
                  ? WordsPalette.violet
                  : WordsPalette.ink,
              backgroundColor: Colors.white.withValues(alpha: .28),
              side: BorderSide(
                color: WordsPalette.lavender.withValues(alpha: .8),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            icon: Icon(
              favorite ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              size: 23,
            ),
            onPressed: onFavorite,
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
