import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// An occasional, locally rendered vignette. No network or game state involved.
class HomeWordChase extends StatefulWidget {
  const HomeWordChase({super.key, required this.language});
  final String language;
  static const runner = AssetImage('assets/images/home_runner.png');
  static const duration = Duration(milliseconds: 7200);

  @override
  State<HomeWordChase> createState() => _HomeWordChaseState();
}

class _HomeWordChaseState extends State<HomeWordChase>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller;
  ImageStream? _stream;
  ImageInfo? _sprite;
  late final ImageStreamListener _imageListener;
  ScrollPosition? _scroll;
  Timer? _rest;
  bool _paused = false;
  bool _tickerEnabled = true;
  bool _reduceMotion = false;
  bool _foreground = true;
  bool _inViewport = true;

  bool get _canPlay =>
      !_paused &&
      _tickerEnabled &&
      !_reduceMotion &&
      _foreground &&
      _inViewport &&
      _sprite != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller =
        AnimationController(vsync: this, duration: HomeWordChase.duration)
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed && _canPlay) {
              _rest?.cancel();
              _rest = Timer(const Duration(seconds: 9), () {
                _rest = null;
                if (mounted && _canPlay) _controller.forward(from: 0);
              });
            }
          });
    _imageListener = ImageStreamListener((info, _) {
      if (!mounted) {
        info.dispose();
        return;
      }
      setState(() {
        _sprite?.dispose();
        _sprite = info;
      });
      _sync();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tickerEnabled = TickerMode.of(context);
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    final scroll = Scrollable.maybeOf(context)?.position;
    if (scroll != _scroll) {
      _scroll?.removeListener(_checkViewport);
      _scroll = scroll?..addListener(_checkViewport);
    }
    _stream ??= HomeWordChase.runner.resolve(
      createLocalImageConfiguration(context),
    )..addListener(_imageListener);
    _sync();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _checkViewport();
    });
  }

  void _checkViewport() {
    final box = context.findRenderObject();
    final viewport = _scroll?.context.notificationContext?.findRenderObject();
    if (box is! RenderBox ||
        !box.hasSize ||
        viewport is! RenderBox ||
        !viewport.hasSize) {
      return;
    }
    final top = box.localToGlobal(Offset.zero).dy;
    final viewportTop = viewport.localToGlobal(Offset.zero).dy;
    final visible =
        top + box.size.height > viewportTop &&
        top < viewportTop + viewport.size.height;
    if (visible != _inViewport) {
      _inViewport = visible;
      _sync();
    }
  }

  void _sync() {
    if (!_canPlay) {
      _rest?.cancel();
      _rest = null;
      _controller.stop();
    } else if (!_controller.isAnimating && _rest == null) {
      _controller.forward(from: _controller.isCompleted ? 0 : null);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scroll?.removeListener(_checkViewport);
    _stream?.removeListener(_imageListener);
    _sprite?.dispose();
    _rest?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.language == 'tr';
    return AspectRatio(
      aspectRatio: 390 / 190,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Semantics(
            image: true,
            label: tr
                ? 'Wordly karakteri kaçan kelimeleri yakalıyor'
                : 'The Wordly character chases runaway words',
            child: ExcludeSemantics(
              child: RepaintBoundary(
                key: const ValueKey('home-chase-scene'),
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) => CustomPaint(
                    painter: _ChasePainter(
                      t: _reduceMotion ? .94 : _controller.value,
                      sprite: _sprite?.image,
                      tr: tr,
                      font:
                          Theme.of(context).textTheme.bodyMedium?.fontFamily ??
                          'Roboto',
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (!_reduceMotion)
            Positioned(
              right: 0,
              top: 0,
              child: IconButton(
                key: const ValueKey('home-chase-toggle'),
                tooltip: tr
                    ? (_paused ? 'Animasyonu oynat' : 'Animasyonu duraklat')
                    : (_paused ? 'Play animation' : 'Pause animation'),
                style: IconButton.styleFrom(
                  foregroundColor: const Color(0xFFD8CCFF),
                  backgroundColor: const Color(0x182E205F),
                  minimumSize: const Size(44, 44),
                ),
                onPressed: () {
                  setState(() => _paused = !_paused);
                  _sync();
                },
                icon: Icon(
                  _paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                  size: 19,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ChasePainter extends CustomPainter {
  const _ChasePainter({
    required this.t,
    required this.sprite,
    required this.tr,
    required this.font,
  });
  final double t;
  final ui.Image? sprite;
  final bool tr;
  final String font;
  static const purple = Color(0xFFB98AFF);
  static const cyan = Color(0xFF82E7FF);
  double phase(double a, double b) => ((t - a) / (b - a)).clamp(0, 1);
  double ease(double a, double b) =>
      Curves.easeInOutCubic.transform(phase(a, b));

  void glow(Canvas c, Offset p, double radius, Color color, double alpha) {
    c.drawCircle(
      p,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: p, radius: radius)),
    );
  }

  void text(
    Canvas c,
    String value,
    Offset p,
    double size,
    Color color, {
    bool center = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          fontFamily: font,
          fontSize: size,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      c,
      p - (center ? Offset(tp.width / 2, tp.height / 2) : Offset.zero),
    );
  }

  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.clipRect(Offset.zero & size);
    c.scale(size.width / 390, size.height / 190);
    final running = t < .82;
    final time = t * 7.2;
    final stride = math.sin(time * math.pi * 8);
    final chase = Curves.easeInOut.transform(phase(.02, .82));
    final runnerX = 52 + chase * 187;
    final jump = math.sin(math.pi * phase(.66, .8)) * 16;
    final ground = const Offset(210, 166);
    glow(c, const Offset(210, 120), 160, const Color(0xFF7147E9), .19);
    glow(c, const Offset(290, 150), 80, cyan, .09);
    // A drifting holographic track provides parallax beneath the chase.
    for (var i = 0; i < 9; i++) {
      final x = (i * 57 - (running ? time * 35 : 0.0)) % 470 - 40;
      c.drawLine(
        Offset(x, 174),
        Offset(210 + (x - 210) * .3, 116),
        Paint()
          ..color = purple.withValues(alpha: .09)
          ..strokeWidth = .6,
      );
    }
    for (var i = 0; i < 4; i++) {
      final y = 130 + i * 13.0;
      c.drawLine(
        Offset(25, y),
        Offset(370, y),
        Paint()
          ..color = cyan.withValues(alpha: .04 + i * .015)
          ..strokeWidth = .6,
      );
    }
    final road = Path()
      ..moveTo(14, 165)
      ..quadraticBezierTo(190, 183, 380, 159);
    c.drawPath(
      road,
      Paint()
        ..color = purple.withValues(alpha: .15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    c.drawPath(
      road,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x00B98AFF), purple, cyan, Color(0x0082E7FF)],
        ).createShader(const Rect.fromLTWH(0, 155, 390, 20))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    for (var i = 0; i < 16; i++) {
      final x = (i * 67.3 - time * 12) % 370;
      final y = 48 + (i * 37.7) % 108;
      c.drawCircle(
        Offset(x, y),
        i % 4 == 0 ? 1.3 : .6,
        Paint()
          ..color = (i.isEven ? cyan : purple).withValues(
            alpha: .2 + .15 * math.sin(time * 2 + i),
          ),
      );
    }
    text(
      c,
      tr ? 'KELİME PEŞİNDE' : 'WORDS ON THE RUN',
      const Offset(4, 7),
      9,
      purple.withValues(alpha: .8),
    );
    // Runners made from real sprite frames, with additional leap and anticipation.
    c.drawOval(
      Rect.fromCenter(
        center: Offset(runnerX, ground.dy),
        width: 65 - jump,
        height: 7,
      ),
      Paint()
        ..color = const Color(0xFF08041E).withValues(alpha: .5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    if (sprite != null) {
      final frame = running ? (time * 12).floor() % 8 : 3;
      // Trim to each pose's actual transparent gutter instead of cutting hands
      // at the nominal grid boundary. Bounds are normalized to the source sheet.
      const edges = [0.0, 500 / 1792, 940 / 1792, 1330 / 1792, 1.0];
      final column = frame % 4;
      final left = edges[column] * sprite!.width;
      final width = (edges[column + 1] - edges[column]) * sprite!.width;
      final h = sprite!.height / 2;
      final src = Rect.fromLTWH(left, (frame ~/ 4) * h, width, h);
      final targetWidth = 160 * width / h;
      final bob = running ? stride.abs() * -2 : 0.0;
      c.save();
      c.translate(runnerX, 98 - jump + bob);
      c.rotate(running ? -.035 + jump * .002 : -.04);
      // The lower atlas row holds opposite-facing strides; mirror those in code.
      if (frame >= 4) {
        c.scale(-1, 1);
      }
      c.drawImageRect(
        sprite!,
        src,
        Rect.fromLTWH(-targetWidth / 2, -80, targetWidth, 160),
        Paint()..filterQuality = FilterQuality.medium,
      );
      c.restore();
    }
    // Small speed dashes follow the girl's feet and turn into catch sparkles.
    if (running) {
      for (var i = 0; i < 5; i++) {
        final u = (time * 2 + i * .2) % 1;
        c.drawLine(
          Offset(runnerX - 22 - u * 45, 141 + i * 4),
          Offset(runnerX - 12 - u * 45, 141 + i * 4),
          Paint()
            ..color = cyan.withValues(alpha: (1 - u) * .35)
            ..strokeWidth = 1
            ..strokeCap = StrokeCap.round,
        );
      }
    }
    const labels = ['learn', 'hello', 'dream'];
    for (var i = 2; i >= 0; i--) {
      final caught = i == 0 ? ease(.72, .81) : 0.0;
      final escape = i == 0 ? 0.0 : ease(.61 + i * .03, .93) * 180;
      final x = runnerX + 86 + i * 82 + escape;
      final bounce = running ? math.sin(time * 10 + i * 2).abs() * 7 : 0.0;
      final dodge = i == 1 ? math.sin(math.pi * phase(.47, .61)) * 45 : 0.0;
      final y = 126 - bounce - dodge - caught * 64;
      _word(c, labels[i], Offset(x, y), time + i * .7, caught, i);
    }
    final reaction = ease(.49, .52) * (1 - ease(.6, .63));
    final success = ease(.79, .84);
    if (reaction > 0) {
      _bubble(
        c,
        tr ? 'Hey! Kaçma!' : 'Hey! Come back!',
        Offset(runnerX - 50, 26),
        reaction,
      );
    }
    if (success > 0) {
      _bubble(
        c,
        tr ? 'Yakaladım!' : 'Got you!',
        Offset(runnerX - 50, 26),
        success,
      );
      final pulse = phase(.76, .9);
      for (var i = 0; i < 12; i++) {
        final angle = i / 12 * math.pi * 2;
        final p =
            Offset(runnerX + 45, 59) +
            Offset(math.cos(angle), math.sin(angle)) * (10 + pulse * 38);
        c.drawCircle(
          p,
          1.6 * (1 - pulse),
          Paint()
            ..color = (i.isEven ? cyan : purple).withValues(alpha: 1 - pulse),
        );
      }
    }
    c.restore();
  }

  void _word(
    Canvas c,
    String label,
    Offset position,
    double time,
    double caught,
    int index,
  ) {
    c.save();
    c.translate(position.dx, position.dy);
    final tilt = math.sin(time * 9) * .07 * (1 - caught);
    c.rotate(tilt);
    final color = index.isEven ? purple : cyan;
    final gait = math.sin(time * 16) * (1 - caught);
    for (var side = -1; side <= 1; side += 2) {
      final hip = Offset(side * 13.0, 15);
      final knee = Offset(side * 14 + gait * side * 7, 23);
      final foot = Offset(side * 14 - gait * side * 10, 32 - gait.abs() * 5);
      final leg = Path()
        ..moveTo(hip.dx, hip.dy)
        ..lineTo(knee.dx, knee.dy)
        ..lineTo(foot.dx, foot.dy);
      c.drawPath(
        leg,
        Paint()
          ..color = color.withValues(alpha: 1 - caught)
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
      c.drawOval(
        Rect.fromCenter(center: foot + const Offset(3, 0), width: 9, height: 4),
        Paint()..color = const Color(0xFFEDE4FF).withValues(alpha: 1 - caught),
      );
    }
    const rect = Rect.fromLTWH(-33, -15, 66, 31);
    glow(c, Offset.zero, 49, color, .2);
    final r = RRect.fromRectAndRadius(rect, const Radius.circular(10));
    c.drawRRect(
      r.shift(const Offset(0, 3)),
      Paint()..color = const Color(0xFF30205D),
    );
    c.drawRRect(
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: index.isEven
              ? [const Color(0xFFB887FF), const Color(0xFF7144E8)]
              : [const Color(0xFF84DFFF), const Color(0xFF4976DD)],
        ).createShader(rect),
    );
    c.drawRRect(
      r,
      Paint()
        ..color = const Color(0xFFE1D4FF).withValues(alpha: .6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .8,
    );
    text(c, label, const Offset(0, -1), 15, Colors.white, center: true);
    c.restore();
  }

  void _bubble(Canvas c, String label, Offset p, double opacity) {
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontFamily: font,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF28204B),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final rect = Rect.fromCenter(center: p, width: tp.width + 20, height: 25);
    c.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(11)),
      Paint()..color = const Color(0xFFECE1FF).withValues(alpha: opacity),
    );
    final tail = Path()
      ..moveTo(p.dx + 7, p.dy + 10)
      ..lineTo(p.dx + 6, p.dy + 19)
      ..lineTo(p.dx + 16, p.dy + 10)
      ..close();
    c.drawPath(
      tail,
      Paint()..color = const Color(0xFFECE1FF).withValues(alpha: opacity),
    );
    c.saveLayer(rect, Paint()..color = Colors.white.withValues(alpha: opacity));
    tp.paint(c, p - Offset(tp.width / 2, tp.height / 2));
    c.restore();
  }

  @override
  bool shouldRepaint(_ChasePainter old) =>
      t != old.t || sprite != old.sprite || tr != old.tr || font != old.font;
}
