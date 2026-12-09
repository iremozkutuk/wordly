import 'package:flutter/material.dart';
import 'package:wordly/app/theme/text_styles.dart';
import '../../domain/word.dart';
import 'words_surface.dart';

class WordDetailBackground extends StatelessWidget {
  const WordDetailBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFEDE4FF), Color(0xFFFAFAFF), Color(0xFFEEE9FF)],
        stops: [0, .45, 1],
      ),
    ),
    child: CustomPaint(painter: const _DetailWaves(), child: child),
  );
}

class _DetailWaves extends CustomPainter {
  const _DetailWaves({this.panel = false});
  final bool panel;

  @override
  void paint(Canvas canvas, Size size) {
    if (!panel) {
      final corner = Path()
        ..moveTo(size.width * .4, 0)
        ..quadraticBezierTo(
          size.width * .65,
          size.height * .1,
          size.width,
          size.height * .11,
        )
        ..lineTo(size.width, 0)
        ..close();
      canvas.drawPath(
        corner,
        Paint()..color = const Color(0xFFD2C1FC).withValues(alpha: .2),
      );
    }
    final wave = Path()
      ..moveTo(0, size.height * (panel ? .85 : .8))
      ..cubicTo(
        size.width * .32,
        size.height * (panel ? .5 : 1.02),
        size.width * .46,
        size.height * (panel ? 1.3 : .81),
        size.width * .72,
        size.height * (panel ? .45 : .93),
      )
      ..quadraticBezierTo(
        size.width * .88,
        size.height * (panel ? .17 : .85),
        size.width,
        size.height * (panel ? .35 : .87),
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      wave,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFEEE4FF), Color(0xFFE1D9FF)],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_DetailWaves oldDelegate) => oldDelegate.panel != panel;
}

class DetailIconButton extends StatelessWidget {
  const DetailIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.circular = false,
    this.selected = false,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool circular, selected;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    isSelected: selected,
    style: IconButton.styleFrom(
      foregroundColor: circular || icon != Icons.chevron_left_rounded
          ? const Color(0xFF5730B7)
          : WordsPalette.ink,
      backgroundColor: Colors.white.withValues(alpha: .5),
      minimumSize: const Size(42, 42),
      side: const BorderSide(color: Colors.white, width: 1.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(circular ? 30 : 14),
      ),
    ),
    icon: Icon(icon, size: circular ? 23 : 26),
  );
}

class DetailWordHero extends StatelessWidget {
  const DetailWordHero({
    super.key,
    required this.word,
    required this.speakTooltip,
    required this.onSpeak,
  });
  final Word word;
  final String speakTooltip;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      border: Border.all(
        color: Colors.white.withValues(alpha: .85),
        width: 1.5,
      ),
      gradient: const LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [Color(0xFFD9EEFF), Color(0xFFF1E9FF), Color(0xFFE3CCFB)],
      ),
    ),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final spacious =
            constraints.maxWidth >= 300 &&
            MediaQuery.textScalerOf(context).scale(16) < 24;
        final content = Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE0C6FF), Color(0xFFF5E7FE)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  word.level,
                  style: TextStyle(
                    color: Color(0xFF8D3CFA),
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    fontFamily: AppTextStyles.pageTitle.fontFamily,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                word.english,
                style: TextStyle(
                  color: const Color(0xFF07051A),
                  fontSize: word.english.length > 11 ? 32 : 43,
                  height: 1.12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.5,
                  fontFamily: AppTextStyles.pageTitle.fontFamily,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  if (word.pronunciation.isNotEmpty)
                    Text(
                      word.pronunciation,
                      style: const TextStyle(
                        color: Color(0xFF7C7894),
                        fontSize: 18,
                      ),
                    ),
                  DetailIconButton(
                    key: const ValueKey('detail-speak'),
                    icon: Icons.volume_up_outlined,
                    tooltip: speakTooltip,
                    circular: true,
                    onPressed: onSpeak,
                  ),
                ],
              ),
            ],
          ),
        );
        if (!spacious) return content;
        return Stack(
          alignment: Alignment.centerLeft,
          children: [
            Padding(
              padding: EdgeInsets.only(right: constraints.maxWidth * .32),
              child: content,
            ),
            Positioned(
              right: -1,
              child: IgnorePointer(
                child: Image.asset(
                  'assets/images/words_flashcards.png',
                  width: constraints.maxWidth * .43,
                  height: 150,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class DetailInfoPanel extends StatelessWidget {
  const DetailInfoPanel({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.blue = false,
  });
  final String title;
  final IconData icon;
  final Widget child;
  final bool blue;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .72),
      borderRadius: BorderRadius.circular(25),
      border: Border.all(color: Colors.white, width: 2),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFFBAA3EC).withValues(alpha: .1),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: CustomPaint(
      painter: const _DetailWaves(panel: true),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: blue
                        ? const Color(0xFFE5EDFF)
                        : const Color(0xFFF7EAFE),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: blue
                        ? const Color(0xFF6540EC)
                        : const Color(0xFF773AD9),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: Color(0xFF5730B7),
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      fontFamily: AppTextStyles.pageTitle.fontFamily,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    ),
  );
}

class DetailActionButton extends StatelessWidget {
  const DetailActionButton({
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
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      gradient: primary
          ? const LinearGradient(
              colors: [Color(0xFF8046FA), Color(0xFF4145B4), Color(0xFF9952F2)],
            )
          : null,
      border: Border.all(
        color: primary ? Colors.white : const Color(0xFFAD85FF),
        width: 1.3,
      ),
    ),
    child: CustomPaint(
      painter: primary ? const _ButtonRings() : null,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: primary ? Colors.white : const Color(0xFF5836B7),
          disabledForegroundColor: primary ? Colors.white : WordsPalette.muted,
          padding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: primary ? 18 : 15,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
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
                style:  TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppTextStyles.pageTitle.fontFamily,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ButtonRings extends CustomPainter {
  const _ButtonRings();
  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 1; i < 5; i++) {
      canvas.drawCircle(
        const Offset(18, 0),
        i * 17,
        Paint()
          ..color = Colors.white.withValues(alpha: .1)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }
  }

  @override
  bool shouldRepaint(_ButtonRings oldDelegate) => false;
}
