import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../words/domain/word.dart';
import '../../../words/presentation/widgets/words_surface.dart';

class PracticeBackground extends StatelessWidget {
  const PracticeBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFEEE3FF), Color(0xFFFAFAFF), Color(0xFFF0EBFF)],
        stops: [0, .42, 1],
      ),
    ),
    child: CustomPaint(painter: const _PracticeWaves(), child: child),
  );
}

class _PracticeWaves extends CustomPainter {
  const _PracticeWaves({this.card = false});
  final bool card;
  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 2; i++) {
      final path = Path()
        ..moveTo(0, size.height * ((card ? .8 : .48) + i * .11))
        ..cubicTo(
          size.width * .22,
          size.height * ((card ? .65 : .58) + i * .1),
          size.width * .4,
          size.height * ((card ? 1.15 : .96) - i * .1),
          size.width,
          size.height * ((card ? .65 : .58) + i * .22),
        )
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        path,
        Paint()..color = const Color(0xFFBDA7FF).withValues(alpha: .12),
      );
    }
  }

  @override
  bool shouldRepaint(_PracticeWaves oldDelegate) => oldDelegate.card != card;
}

class PracticeIconButton extends StatelessWidget {
  const PracticeIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color = WordsPalette.ink,
    this.circular = false,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color color;
  final bool circular;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    style: IconButton.styleFrom(
      foregroundColor: color,
      backgroundColor: Colors.white.withValues(alpha: .45),
      side: const BorderSide(color: Colors.white, width: 1.5),
      minimumSize: const Size(44, 44),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(circular ? 40 : 14),
      ),
    ),
    icon: Icon(icon, size: 27),
  );
}

class PracticeHero extends StatelessWidget {
  const PracticeHero({super.key, required this.eyebrow, required this.title});
  final String eyebrow, title;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: Colors.white.withValues(alpha: .8), width: 1.4),
      gradient: const LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [Color(0xFFD9ECFF), Color(0xFFF5E9FF), Color(0xFFD7CDFF)],
      ),
    ),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final largeText = MediaQuery.textScalerOf(context).scale(16) > 23;
        return Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 0, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      eyebrow,
                      style: const TextStyle(
                        color: Color(0xFF9560ED),
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2.1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      title,
                      style: const TextStyle(
                        color: WordsPalette.ink,
                        fontSize: 24,
                        height: 1.17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.8,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!largeText)
              SizedBox(
                width: constraints.maxWidth * .31,
                height: 136,
                child: OverflowBox(
                  minWidth: 0,
                  maxWidth: 124,
                  minHeight: 0,
                  maxHeight: 158,
                  child: Image.asset(
                    'assets/images/words_flashcards.png',
                    width: 124,
                    height: 124,
                    excludeFromSemantics: true,
                  ),
                ),
              )
            else
              const SizedBox(width: 20),
          ],
        );
      },
    ),
  );
}

class PracticeWordCard extends StatelessWidget {
  const PracticeWordCard({
    super.key,
    required this.word,
    required this.revealed,
    required this.favorite,
    required this.category,
    required this.hint,
    required this.hideHint,
    required this.speakTooltip,
    required this.favoriteTooltip,
    required this.onReveal,
    required this.onSpeak,
    required this.onFavorite,
  });
  final Word word;
  final bool revealed, favorite;
  final String category, hint, hideHint, speakTooltip, favoriteTooltip;
  final VoidCallback onReveal, onSpeak, onFavorite;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: Colors.white, width: 2),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: .8),
          const Color(0xFFF8F6FF).withValues(alpha: .92),
        ],
      ),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF9A75E7).withValues(alpha: .13),
          blurRadius: 28,
          offset: const Offset(0, 12),
        ),
      ],
    ),
    child: CustomPaint(
      painter: const _PracticeWaves(card: true),
      child: Stack(
        children: [
          Positioned(
            right: 2,
            bottom: 5,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: Opacity(
                  opacity: revealed ? .25 : 1,
                  child: const _IdeaCards(),
                ),
              ),
            ),
          ),
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
                child: Row(
                  children: [
                    PracticeIconButton(
                      circular: true,
                      icon: Icons.volume_up_outlined,
                      tooltip: speakTooltip,
                      color: const Color(0xFF6550AD),
                      onPressed: onSpeak,
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: favoriteTooltip,
                      onPressed: onFavorite,
                      color: favorite
                          ? WordsPalette.violet
                          : const Color(0xFF89849F),
                      icon: Icon(
                        favorite
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),
              Semantics(
                button: true,
                label: revealed ? hideHint : hint,
                child: InkWell(
                  key: const ValueKey('practice-card-content'),
                  onTap: onReveal,
                  borderRadius: BorderRadius.circular(26),
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 242),
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 48),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEDE6FF),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            word.level,
                            style: const TextStyle(
                              color: Color(0xFF8650DF),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          word.english,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: WordsPalette.ink,
                            fontSize: word.english.length > 12 ? 30 : 38,
                            height: 1.1,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.3,
                          ),
                        ),
                        if (word.pronunciation.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Text(
                            word.pronunciation,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF7B778F),
                              fontSize: 20,
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        Container(
                          width: 24,
                          height: 2,
                          decoration: BoxDecoration(
                            color: const Color(0xFFD2C0FF),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(height: 14),
                        if (revealed) ...[
                          Text(
                            word.turkish,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: WordsPalette.ink,
                              fontSize: 25,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (word.example.isNotEmpty) ...[
                            const SizedBox(height: 18),
                            Text(
                              word.example,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: WordsPalette.ink,
                                fontSize: 15,
                                height: 1.5,
                              ),
                            ),
                          ],
                          if (word.translation.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              word.translation,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: WordsPalette.muted,
                                fontSize: 14,
                                height: 1.5,
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),
                          Text(
                            category,
                            style: const TextStyle(
                              color: Color(0xFF9060D8),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Text(
                          revealed ? hideHint : hint,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF89849F),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _IdeaCards extends StatelessWidget {
  const _IdeaCards();
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 96,
    height: 86,
    child: Transform.rotate(
      angle: math.pi / 7,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (var i = 2; i >= 0; i--)
            Transform.translate(
              offset: Offset(i * 3, i * 7.0),
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: .8),
                    width: 1.5,
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: i == 0
                        ? [const Color(0xFFF5EEFF), const Color(0xFFC6B6FF)]
                        : [const Color(0xFFCFBFFF), const Color(0xFF8361EE)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF8060D8).withValues(alpha: .2),
                      blurRadius: 10,
                      offset: const Offset(3, 6),
                    ),
                  ],
                ),
                child: i == 0
                    ? const Icon(
                        Icons.lightbulb_rounded,
                        color: Color(0xFF9A7CEB),
                        size: 35,
                      )
                    : null,
              ),
            ),
        ],
      ),
    ),
  );
}

class PracticeActionButton extends StatelessWidget {
  const PracticeActionButton({
    super.key,
    required this.primary,
    required this.icon,
    required this.label,
    required this.onPressed,
  });
  final bool primary;
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      gradient: primary
          ? const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF9C6AF6), Color(0xFF5842A4), Color(0xFF8F61DF)],
            )
          : null,
      border: Border.all(
        color: primary ? Colors.white : const Color(0xFFAD85FF),
        width: 1.3,
      ),
      boxShadow: primary
          ? [
              BoxShadow(
                color: const Color(0xFF9E75F1).withValues(alpha: .18),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ]
          : null,
    ),
    child: TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: primary ? Colors.white : const Color(0xFF6847B5),
        disabledForegroundColor: primary
            ? Colors.white.withValues(alpha: .75)
            : WordsPalette.muted,
        padding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: primary ? 21 : 15,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 23),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    ),
  );
}
