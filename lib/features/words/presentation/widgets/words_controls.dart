import 'package:flutter/material.dart';
import 'package:wordly/app/theme/text_styles.dart';
import '../../../learning/domain/learning_state.dart';
import 'words_surface.dart';

class WordCollections extends StatelessWidget {
  const WordCollections({
    super.key,
    required this.learning,
    required this.value,
    required this.onChanged,
  });
  final LearningState learning;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final items = [
      ('all', learning.text('Tümü', 'All'), Icons.grid_view_rounded),
      (
        'favorites',
        learning.text('Favoriler', 'Favorites'),
        Icons.star_border_rounded,
      ),
      (
        'learned',
        learning.text('Öğrenilen', 'Learned'),
        Icons.check_circle_outline_rounded,
      ),
    ];
    final large = MediaQuery.textScalerOf(context).scale(16) > 23;
    final tabs = items.map((item) {
      final selected = value == item.$1;
      return Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => onChanged(item.$1),
          child: Semantics(
            selected: selected,
            button: true,
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: selected
                    ? const LinearGradient(
                        begin: Alignment.bottomLeft,
                        end: Alignment.topRight,
                        colors: [
                          Color(0xFF7028FF),
                          Color(0xFFAE57FF),
                          Color(0xFFEF7EEA),
                        ],
                      )
                    : null,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    item.$3,
                    color: selected ? Colors.white : WordsPalette.ink,
                    size: 19,
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      item.$2,
                      style: TextStyle(
                        color: selected ? Colors.white : WordsPalette.ink,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        fontFamily: AppTextStyles.pageTitle.fontFamily,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }).toList();
    return LibrarySurface(
      radius: 23,
      child: large
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: tabs,
            )
          : Row(children: tabs.map((tab) => Expanded(child: tab)).toList()),
    );
  }
}

class WordFilterField extends StatelessWidget {
  const WordFilterField({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.items,
    required this.onChanged,
  });
  final String label, value;
  final IconData icon;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) => LibrarySurface(
    radius: 19,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 38,
            decoration: BoxDecoration(
              color: WordsPalette.violet.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 24, color: WordsPalette.violet),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: WordsPalette.muted,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 3),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: value,
                    isExpanded: true,
                    isDense: true,
                    dropdownColor: const Color(0xFFF5EFFF),
                    borderRadius: BorderRadius.circular(18),
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: WordsPalette.ink,
                      size: 21,
                    ),
                    style: const TextStyle(
                      color: WordsPalette.ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    items: items,
                    onChanged: onChanged,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class WordPracticeCard extends StatelessWidget {
  const WordPracticeCard({
    super.key,
    required this.learning,
    required this.count,
    required this.onTap,
  });
  final LearningState learning;
  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final large = MediaQuery.textScalerOf(context).scale(16) > 23;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [Color(0xFF153E93), Color(0xFF161646), Color(0xFF7731F6)],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: .95)),
        boxShadow: [
          BoxShadow(
            color: WordsPalette.violet.withValues(alpha: .35),
            blurRadius: 25,
            offset: const Offset(3, 6),
          ),
        ],
      ),
      child: CustomPaint(
        painter: const LibraryWaves(Color(0xFFE89FFF)),
        child: Material(
          color: Colors.transparent,
          child: ListTile(
            key: const ValueKey('start-practice'),
            enabled: onTap != null,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            leading: large ? null : const _PracticeCards(),
            title: Text(
              learning.text('Kelime pratiği', 'Word practice'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                learning.text(
                  '$count kelimeyi kartlarla öğren, ardından kendini test et. Mevcut filtrelerin geçerlidir.',
                  'Learn $count words with flashcards, then test yourself. Uses your current filters.',
                ),
                style: const TextStyle(
                  color: Color(0xFFC6B4F3),
                  fontSize: 11,
                  height: 1.45,
                ),
              ),
            ),
            trailing: Container(
              width: 33,
              height: 36,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFF9850FF), Color(0xFF5A29CB)],
                ),
              ),
              child: const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 23,
              ),
            ),
            onTap: onTap,
          ),
        ),
      ),
    );
  }
}

class _PracticeCards extends StatelessWidget {
  const _PracticeCards();
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 56,
    height: 56,
    child: Stack(
      alignment: Alignment.center,
      children: [
        for (var i = 2; i >= 0; i--)
          Transform.translate(
            offset: Offset(-i * 4, i * 2),
            child: Transform.rotate(
              angle: -.27 - i * .1,
              child: Container(
                width: 38,
                height: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(7),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: i == 0
                        ? [const Color(0xFFF9ECFF), const Color(0xFFC58BFF)]
                        : [const Color(0xFFA48BFF), const Color(0xFF5C3DD7)],
                  ),
                  border: Border.all(color: Colors.white.withValues(alpha: .7)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .16),
                      blurRadius: 8,
                      offset: const Offset(2, 4),
                    ),
                  ],
                ),
                child: i == 0
                    ? const Icon(
                        Icons.bolt_rounded,
                        color: WordsPalette.violet,
                        size: 31,
                      )
                    : null,
              ),
            ),
          ),
      ],
    ),
  );
}
