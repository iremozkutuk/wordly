import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

class HomeBackground extends StatelessWidget {
  const HomeBackground({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          HomePalette.midnight,
          HomePalette.deepPurple,
          HomePalette.lavender,
        ],
        stops: [0, .48, 1],
      ),
    ),
    child: CustomPaint(painter: const _HomeWaves(), child: child),
  );
}

class _HomeWaves extends CustomPainter {
  const _HomeWaves();
  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final glow = Paint()
      ..shader =
          RadialGradient(
            colors: [
              HomePalette.violet.withValues(alpha: .7),
              HomePalette.violet.withValues(alpha: 0),
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width, size.height * .35),
              radius: size.width * .9,
            ),
          );
    canvas.drawRect(bounds, glow);
    final wave = Path()
      ..moveTo(0, size.height * .39)
      ..cubicTo(
        size.width * .32,
        size.height * .52,
        size.width * .86,
        size.height * .42,
        size.width,
        size.height * .27,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      wave,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            HomePalette.lilac,
            HomePalette.lavender,
            HomePalette.cardTop,
          ],
        ).createShader(bounds),
    );
    final topOrb = Rect.fromCircle(
      center: Offset(size.width * .53, -size.width * .22),
      radius: size.width * .34,
    );
    canvas.drawOval(
      topOrb,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment.bottomRight,
          colors: [
            HomePalette.violet,
            HomePalette.deepPurple,
            HomePalette.navy,
          ],
        ).createShader(topOrb),
    );
    canvas.drawOval(
      topOrb,
      Paint()
        ..color = HomePalette.lilac.withValues(alpha: .25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    final bottomWave = Path()
      ..moveTo(0, size.height * .91)
      ..quadraticBezierTo(
        size.width * .45,
        size.height * .99,
        size.width,
        size.height * .89,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      bottomWave,
      Paint()
        ..shader = const LinearGradient(
          colors: [HomePalette.violet, HomePalette.deepPurple],
        ).createShader(bounds),
    );
  }

  @override
  bool shouldRepaint(_HomeWaves oldDelegate) => false;
}
