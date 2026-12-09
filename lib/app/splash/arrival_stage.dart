import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

double arrivalPhase(double t, double a, double b) =>
    ((t - a) / (b - a)).clamp(0, 1);
double arrivalEase(double t, double a, double b) =>
    Curves.easeInOutCubic.transform(arrivalPhase(t, a, b));

/// Shared final pose: the splash lands in precisely the login hero's coordinate space.
class ArrivalStage extends StatefulWidget {
  const ArrivalStage({super.key, this.progress = 1});
  final double progress;
  static const assets = [
    AssetImage('assets/images/home_runner.png'),
    AssetImage('assets/images/login_arrival.png'),
  ];
  @override
  State<ArrivalStage> createState() => _ArrivalStageState();
}

class _ArrivalStageState extends State<ArrivalStage> {
  final _images = <ImageInfo?>[null, null];
  final _streams = <ImageStream>[];
  final _listeners = <ImageStreamListener>[];
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_streams.isNotEmpty) return;
    for (var i = 0; i < ArrivalStage.assets.length; i++) {
      final stream = ArrivalStage.assets[i].resolve(
        createLocalImageConfiguration(context),
      );
      final listener = ImageStreamListener((info, _) {
        if (!mounted) {
          info.dispose();
          return;
        }
        setState(() {
          _images[i]?.dispose();
          _images[i] = info;
        });
      });
      _streams.add(stream);
      _listeners.add(listener);
      stream.addListener(listener);
    }
  }

  @override
  void dispose() {
    for (var i = 0; i < _streams.length; i++) {
      _streams[i].removeListener(_listeners[i]);
      _images[i]?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AspectRatio(
      aspectRatio: 390 / 220,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _ArrivalPainter(
            widget.progress,
            _images.map((info) => info?.image).toList(),
            Theme.of(context).textTheme.bodyMedium?.fontFamily ?? 'Roboto',
            (MediaQuery.sizeOf(context).height -
                    MediaQuery.paddingOf(context).top -
                    230)
                .clamp(160.0, 450.0),
          ),
        ),
      ),
    ),
  );
}

class LoginBackdrop extends StatelessWidget {
  const LoginBackdrop({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: RadialGradient(
        center: Alignment(.5, -.55),
        radius: 1.15,
        colors: [Color(0xFF35216C), Color(0xFF110B2D), Color(0xFF0D082C)],
      ),
    ),
    child: child,
  );
}

class LoginBrand extends StatelessWidget {
  const LoginBrand({super.key});
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          'assets/images/splash_logo.png',
          width: 30,
          height: 30,
          excludeFromSemantics: true,
        ),
        const SizedBox(width: 8),
        const Text(
          'Wordly',
          style: TextStyle(
            color: Colors.white,
            fontSize: 23,
            fontWeight: FontWeight.w800,
            letterSpacing: -.8,
          ),
        ),
      ],
    ),
  );
}

class _ArrivalPainter extends CustomPainter {
  _ArrivalPainter(this.t, this.images, this.font, this.runY);
  final double t, runY;
  final List<ui.Image?> images;
  final String font;
  static const purple = Color(0xFFB98AFF), blue = Color(0xFF7CE2FF);
  void glow(Canvas c, Offset p, double r, Color color, double alpha) {
    c.drawCircle(
      p,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: p, radius: r)),
    );
  }

  void drawImage(
    Canvas c,
    ui.Image? image,
    Rect source,
    Rect target,
    double alpha,
  ) {
    if (image == null || alpha <= 0) return;
    c.drawImageRect(
      image,
      source,
      target,
      Paint()
        ..filterQuality = FilterQuality.medium
        ..color = Colors.white.withValues(alpha: alpha.clamp(0, 1)),
    );
  }

  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 390);
    final caught = arrivalEase(t, .4, .56);
    final pose = arrivalEase(t, .45, .5);
    final lift = arrivalEase(t, .53, .89);
    final arrive = arrivalEase(t, 0, .09);
    final x = 50 + arrivalEase(t, .04, .47) * 190 - lift * 45;
    final y = runY - lift * (runY - 110);
    final character = Offset(x, y);
    final dimension = 230 - lift * 25;
    glow(c, character, 135 - lift * 20, purple, .25 * arrive);
    for (var i = 0; i < 26; i++) {
      final p = Offset(18 + (i * 93.3) % 354, 18 + (i * 61.1) % 500);
      final alpha = .15 + .15 * math.sin(t * 14 + i);
      c.drawCircle(
        p,
        i % 5 == 0 ? 1.5 : .7,
        Paint()
          ..color = (i.isEven ? purple : blue).withValues(
            alpha: alpha * arrive,
          ),
      );
    }
    final trackAlpha = arrive * (1 - lift);
    c.drawOval(
      Rect.fromCenter(center: Offset(195, runY + 98), width: 360, height: 18),
      Paint()
        ..color = blue.withValues(alpha: trackAlpha * .25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    final runner = images[0];
    if (runner != null && pose < 1) {
      final frame = (t * 5.8 * 12).floor() % 8;
      const edges = [0.0, 500 / 1792, 940 / 1792, 1330 / 1792, 1.0];
      final col = frame % 4;
      final src = Rect.fromLTWH(
        edges[col] * runner.width,
        (frame ~/ 4) * runner.height / 2,
        (edges[col + 1] - edges[col]) * runner.width,
        runner.height / 2,
      );
      final width = dimension * src.width / src.height;
      c.save();
      c.translate(x, y - math.sin(t * 140).abs() * 3);
      if (frame >= 4) {
        c.scale(-1, 1);
      }
      drawImage(
        c,
        runner,
        src,
        Rect.fromCenter(center: Offset.zero, width: width, height: dimension),
        arrive * (1 - pose),
      );
      c.restore();
    }
    final landing = images[1];
    if (landing != null) {
      drawImage(
        c,
        landing,
        Rect.fromLTWH(
          0,
          0,
          landing.width.toDouble(),
          landing.height.toDouble(),
        ),
        Rect.fromCenter(center: character, width: dimension, height: dimension),
        pose,
      );
    }
    if (caught > 0) {
      final platform = character + Offset(0, dimension * .45);
      glow(c, platform, 90, blue, caught * .35);
      c.drawOval(
        Rect.fromCenter(center: platform, width: 155 - lift * 25, height: 26),
        Paint()..color = purple.withValues(alpha: caught * .25),
      );
      c.drawOval(
        Rect.fromCenter(center: platform, width: 155 - lift * 25, height: 26),
        Paint()
          ..color = blue.withValues(alpha: caught * .8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
      for (var i = 0; i < 8; i++) {
        final u = (t * 5 + i / 8) % 1;
        final tail =
            platform + Offset(math.sin(i * 2.4) * (32 + u * 22), 15 + u * 65);
        c.drawLine(
          tail,
          tail + const Offset(0, 7),
          Paint()
            ..color = blue.withValues(
              alpha: caught * (1 - u) * (1 - arrivalEase(t, .88, 1)),
            )
            ..strokeWidth = 1.4,
        );
      }
    }
    const words = ['hello', 'dream', 'learn', 'world'];
    for (var i = 0; i < words.length; i++) {
      final chase = arrivalEase(t, .12 + i * .025, .43 + i * .025);
      final initial = Offset(
        -85 - i * 65.0 + chase * (x + 100 + i * 40),
        runY + 20 + math.sin(t * 52 + i) * 8,
      );
      final angle = i / words.length * math.pi * 2 + .35;
      final orbit =
          character +
          Offset(
            math.cos(angle) * (105 - lift * 12),
            65 + math.sin(angle) * 25,
          );
      final p = Offset.lerp(initial, orbit, caught)!;
      final alpha = arrivalPhase(t, .1 + i * .02, .16 + i * .02);
      _word(
        c,
        words[i],
        p,
        alpha,
        i.isEven,
        caught < 1 ? math.sin(t * 90 + i) * .1 : math.sin(angle) * .12,
      );
    }
    if (t > .37 && t < .57) {
      final pulse = math.sin(math.pi * arrivalPhase(t, .37, .57));
      glow(c, character, 160, blue, pulse * .22);
    }
    c.restore();
  }

  void _word(
    Canvas c,
    String word,
    Offset p,
    double alpha,
    bool violet,
    double tilt,
  ) {
    c.save();
    c.translate(p.dx, p.dy);
    c.rotate(tilt);
    const rect = Rect.fromLTWH(-34, -14, 68, 28);
    final rounded = RRect.fromRectAndRadius(rect, const Radius.circular(9));
    c.drawRRect(
      rounded.shift(const Offset(0, 3)),
      Paint()..color = const Color(0xFF302059).withValues(alpha: alpha),
    );
    c.drawRRect(
      rounded,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: violet
              ? [
                  purple.withValues(alpha: alpha),
                  const Color(0xFF7142E1).withValues(alpha: alpha),
                ]
              : [
                  blue.withValues(alpha: alpha),
                  const Color(0xFF4475D8).withValues(alpha: alpha),
                ],
        ).createShader(rect),
    );
    c.drawRRect(
      rounded,
      Paint()
        ..color = Colors.white.withValues(alpha: alpha * .5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .7,
    );
    final text = TextPainter(
      text: TextSpan(
        text: word,
        style: TextStyle(
          fontFamily: font,
          color: Colors.white.withValues(alpha: alpha),
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(c, Offset(-text.width / 2, -text.height / 2));
    c.restore();
  }

  @override
  bool shouldRepaint(_ArrivalPainter old) =>
      old.t != t ||
      old.images != images ||
      old.font != font ||
      old.runY != runY;
}
