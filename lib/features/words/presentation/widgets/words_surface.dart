import 'package:flutter/material.dart';

abstract final class WordsPalette {
  static const ink = Color(0xFF0D082C);
  static const muted = Color(0xFF62558E);
  static const violet = Color(0xFF752BFF);
  static const lavender = Color(0xFFE7DCFF);
}

class WordsBackground extends StatelessWidget {
  const WordsBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF9F6FF), Color(0xFFE2DCFF), Color(0xFFF5F0FF)],
        stops: [0, .5, 1],
      ),
    ),
    child: CustomPaint(painter: const _Atmosphere(), child: child),
  );
}

class _Atmosphere extends CustomPainter {
  const _Atmosphere();

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final corner = Path()
      ..moveTo(size.width * .39, 0)
      ..cubicTo(
        size.width * .47,
        size.height * .14,
        size.width * .84,
        size.height * .04,
        size.width,
        size.height * .27,
      )
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(
      corner,
      Paint()
        ..shader =
            const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFDCCAFF), Color(0xFF7134E9), Color(0xFF100C34)],
            ).createShader(
              Rect.fromLTWH(
                size.width * .4,
                0,
                size.width * .6,
                size.height * .28,
              ),
            ),
    );
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(1, -.3),
          radius: .7,
          colors: [
            const Color(0xFFBC91FF).withValues(alpha: .65),
            Colors.transparent,
          ],
        ).createShader(bounds),
    );
    for (var i = 0; i < 3; i++) {
      final wave = Path()
        ..moveTo(0, size.height * (.72 + i * .09))
        ..cubicTo(
          size.width * .2,
          size.height * (.53 + i * .1),
          size.width * .58,
          size.height * (1.2 - i * .1),
          size.width,
          size.height * (.72 + i * .08),
        )
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        wave,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFFB795FF).withValues(alpha: .09 + i * .05),
              const Color(0xFF7136EF).withValues(alpha: .18 + i * .09),
            ],
          ).createShader(bounds),
      );
    }
  }

  @override
  bool shouldRepaint(_Atmosphere oldDelegate) => false;
}

class LibrarySurface extends StatelessWidget {
  const LibrarySurface({
    super.key,
    required this.child,
    this.accent = WordsPalette.lavender,
    this.radius = 22,
    this.waves = false,
  });
  final Widget child;
  final Color accent;
  final double radius;
  final bool waves;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: .83),
          accent.withValues(alpha: .38),
          Colors.white.withValues(alpha: .58),
        ],
      ),
      border: Border.all(color: Colors.white.withValues(alpha: .85)),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF7654CD).withValues(alpha: .07),
          blurRadius: 18,
          offset: const Offset(0, 5),
        ),
      ],
    ),
    child: CustomPaint(
      painter: waves ? LibraryWaves(accent) : null,
      child: child,
    ),
  );
}

class LibraryWaves extends CustomPainter {
  const LibraryWaves(this.accent);
  final Color accent;
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * .35, size.height)
      ..cubicTo(
        size.width * .67,
        size.height * 1.2,
        size.width * .72,
        -size.height * .5,
        size.width,
        size.height * .3,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = accent.withValues(alpha: .14));
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: .35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .7,
    );
  }

  @override
  bool shouldRepaint(LibraryWaves oldDelegate) => oldDelegate.accent != accent;
}
