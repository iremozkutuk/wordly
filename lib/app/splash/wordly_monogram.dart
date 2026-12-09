import 'dart:math' as math;
import 'package:flutter/material.dart';

/// An accordion-folded W whose glass ribbons contain the vocabulary stream.
class WordlyMonogram extends StatelessWidget {
  const WordlyMonogram({
    super.key,
    required this.opening,
    required this.progress,
  });
  final double opening, progress;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 280,
    height: 240,
    child: RepaintBoundary(
      child: CustomPaint(
        painter: _RibbonW(
          opening: opening,
          progress: progress,
          fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
        ),
      ),
    ),
  );
}

class _RibbonW extends CustomPainter {
  const _RibbonW({
    required this.opening,
    required this.progress,
    required this.fontFamily,
  });
  final double opening, progress;
  final String? fontFamily;
  static const points = [
    Offset(38, 34),
    Offset(88, 194),
    Offset(140, 82),
    Offset(192, 194),
    Offset(242, 34),
  ];
  static const words = [
    ['learn', 'wonder'],
    ['hello', 'dream'],
    ['discover', 'create'],
    ['world', 'grow'],
  ];

  Path _strip(Offset a, Offset b, double width) {
    final delta = b - a;
    final normal = Offset(-delta.dy, delta.dx) / delta.distance * width / 2;
    return Path()
      ..moveTo((a + normal).dx, (a + normal).dy)
      ..lineTo((b + normal).dx, (b + normal).dy)
      ..lineTo((b - normal).dx, (b - normal).dy)
      ..lineTo((a - normal).dx, (a - normal).dy)
      ..close();
  }

  double _phase(double start, double end) =>
      ((progress - start) / (end - start)).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 280, size.height / 240);
    canvas.save();
    canvas.translate(
      (size.width - 280 * scale) / 2,
      (size.height - 240 * scale) / 2,
    );
    canvas.scale(scale);
    // The letter itself unfolds. There are no page rectangles behind the W.
    canvas.translate(140, 120);
    canvas.scale(.09 + .91 * opening, 1);
    canvas.skew(0, (1 - opening) * -.16);
    canvas.translate(-140, -120);

    final paths = [
      for (var i = 0; i < 4; i++) _strip(points[i], points[i + 1], 44),
    ];
    var silhouette = paths.first;
    for (final path in paths.skip(1)) {
      silhouette = Path.combine(PathOperation.union, silhouette, path);
    }
    canvas.drawPath(
      silhouette,
      Paint()
        ..color = const Color(0xFFAA5CFF).withValues(alpha: .35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
    );
    canvas.save();
    canvas.translate(5 + (1 - opening) * 5, 8);
    canvas.drawPath(silhouette, Paint()..color = const Color(0xFF452374));
    canvas.drawPath(
      silhouette,
      Paint()
        ..color = const Color(0xFFB985FF).withValues(alpha: .6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    canvas.restore();

    final flowOpacity = Curves.easeOut.transform(_phase(.18, .38));
    for (var i = 0; i < 4; i++) {
      final a = points[i], b = points[i + 1];
      final delta = b - a;
      final angle = math.atan2(delta.dy, delta.dx);
      final normal = Offset(-delta.dy, delta.dx) / delta.distance;
      final face = paths[i];
      final bounds = face.getBounds();

      canvas.drawPath(
        face,
        Paint()
          ..shader = LinearGradient(
            begin: i.isEven ? Alignment.topLeft : Alignment.bottomLeft,
            end: i.isEven ? Alignment.bottomRight : Alignment.topRight,
            colors: i.isEven
                ? const [
                    Color(0xFFF3DBFF),
                    Color(0xFFA56DF6),
                    Color(0xFF692CCA),
                  ]
                : const [
                    Color(0xFFAD6AFF),
                    Color(0xFFCDA7FF),
                    Color(0xFF83D7FF),
                  ],
          ).createShader(bounds),
      );
      canvas.drawPath(
        face,
        Paint()
          ..color = Colors.white.withValues(alpha: .65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );

      final channel = _strip(a, b, 29);
      canvas.drawPath(
        channel,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF35204F), Color(0xFF211232), Color(0xFF34224F)],
          ).createShader(bounds),
      );

      // Every flowing word and light trail is clipped inside its W ribbon.
      canvas.save();
      canvas.clipPath(channel);
      final sweep = (progress * 2.4 + i * .21) % 1;
      final beam = a + delta * sweep;
      canvas.drawCircle(
        beam,
        32,
        Paint()
          ..color = const Color(0xFFBA80FF).withValues(alpha: flowOpacity * .4)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
      );
      for (var j = 0; j < 2; j++) {
        final position = (progress * 1.65 + i * .17 + j * .5) % 1;
        final point = a + delta * position;
        final label = TextPainter(
          text: TextSpan(
            text: words[i][j],
            style: TextStyle(
              fontFamily: fontFamily,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              letterSpacing: .3,
              color: const Color(0xFFF8EDFF).withValues(alpha: flowOpacity),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        canvas.save();
        canvas.translate(point.dx, point.dy);
        canvas.rotate(angle);
        label.paint(canvas, Offset(-label.width / 2, -label.height / 2));
        canvas.restore();
        label.dispose();
      }
      canvas.restore();

      // Two hairline rails make the words feel embedded in moving glass.
      for (final side in [-1.0, 1.0]) {
        canvas.drawLine(
          a + normal * 16 * side,
          b + normal * 16 * side,
          Paint()
            ..color = const Color(0xFFECDDFF).withValues(alpha: .65)
            ..strokeWidth = .7,
        );
      }
      // A moving specular reflection stays on the ribbon's bevel.
      canvas.save();
      canvas.clipPath(face);
      final glint = a + delta * ((progress * 1.3 + i * .26) % 1);
      canvas.drawLine(
        glint - normal * 30,
        glint + normal * 30,
        Paint()
          ..color = Colors.white.withValues(alpha: .35 * flowOpacity)
          ..strokeWidth = 1.5
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
      );
      canvas.restore();
    }

    // Faceted fold seams connect the four panels like a single accordion.
    for (var i = 1; i < 4; i++) {
      final joint = points[i];
      canvas.drawCircle(
        joint,
        2.4,
        Paint()..color = const Color(0xFFF0D6FF).withValues(alpha: .75),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RibbonW oldDelegate) =>
      oldDelegate.opening != opening ||
      oldDelegate.progress != progress ||
      oldDelegate.fontFamily != fontFamily;
}
