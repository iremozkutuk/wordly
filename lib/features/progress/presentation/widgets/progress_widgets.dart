import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../learning/domain/learning_state.dart';

abstract final class ProgressPalette {
  static const ink = Color(0xFF0D082C);
  static const muted = Color(0xFF6B6191);
  static const purple = Color(0xFF6434DF);
}

class ProgressBackground extends StatelessWidget {
  const ProgressBackground({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFEDE2FF), Color(0xFFF8FAFF), Color(0xFFEAE5FF)],
        stops: [0, .4, 1],
      ),
    ),
    child: CustomPaint(painter: const _Waves(), child: child),
  );
}

class _Waves extends CustomPainter {
  const _Waves({this.card = false, this.accent = const Color(0xFFD0BDFF)});
  final bool card;
  final Color accent;
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height * (card ? .4 : .1))
      ..cubicTo(
        size.width * .25,
        size.height * (card ? .2 : -.1),
        size.width * .08,
        size.height * (card ? .87 : .3),
        size.width * .46,
        size.height * (card ? .67 : .23),
      )
      ..cubicTo(
        size.width * .76,
        size.height * (card ? .83 : .17),
        size.width * .72,
        size.height * (card ? .4 : .37),
        size.width,
        size.height * (card ? .42 : .24),
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: .18),
            accent.withValues(alpha: .42),
          ],
        ).createShader(Offset.zero & size),
    );
    if (card) {
      final lower = Path()
        ..moveTo(0, size.height * .54)
        ..cubicTo(
          size.width * .3,
          size.height * 1.05,
          size.width * .63,
          size.height * .91,
          size.width * .83,
          size.height * .62,
        )
        ..quadraticBezierTo(
          size.width * .93,
          size.height * .44,
          size.width,
          size.height * .6,
        )
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        lower,
        Paint()..color = Colors.white.withValues(alpha: .28),
      );
    }
  }

  @override
  bool shouldRepaint(_Waves oldDelegate) =>
      oldDelegate.card != card || oldDelegate.accent != accent;
}

class ProgressHeader extends StatelessWidget {
  const ProgressHeader({super.key, required this.learning});
  final LearningState learning;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final accessible = MediaQuery.textScalerOf(context).scale(16) > 23;
      final title = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            learning.text('İlerleme', 'Progress'),
            style: const TextStyle(
              color: ProgressPalette.ink,
              fontSize: 36,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            learning.text(
              'Her kelime bir adım ileri.',
              'Every word is a step forward.',
            ),
            style: const TextStyle(
              color: ProgressPalette.muted,
              fontSize: 16,
              height: 1.4,
            ),
          ),
        ],
      );
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 94),
        child: accessible
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: title,
              )
            : Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 100),
                    child: title,
                  ),
                  Positioned(
                    right: -8,
                    child: Image.asset(
                      'assets/images/progress_cards.png',
                      width: constraints.maxWidth * .36,
                      height: 112,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    ),
                  ),
                ],
              ),
      );
    },
  );
}

class _Surface extends StatelessWidget {
  const _Surface({
    required this.child,
    this.onTap,
    this.accent = const Color(0xFFD0BDFF),
  });
  final Widget child;
  final VoidCallback? onTap;
  final Color accent;
  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(25),
      border: Border.all(
        color: Colors.white.withValues(alpha: .95),
        width: 1.5,
      ),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: .82),
          const Color(0xFFF5F2FF).withValues(alpha: .68),
        ],
      ),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFFAB91E3).withValues(alpha: .08),
          blurRadius: 22,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: CustomPaint(
          painter: _Waves(card: true, accent: accent),
          child: child,
        ),
      ),
    ),
  );
}

class ProgressStreakCard extends StatelessWidget {
  const ProgressStreakCard({
    super.key,
    required this.learning,
    required this.today,
    required this.onContinue,
  });
  final LearningState learning;
  final DateTime today;
  final VoidCallback onContinue;
  @override
  Widget build(BuildContext context) {
    final text = learning.text;
    final streak = learning.streak(today);
    final dates = learning.learned.values.toSet();
    final week = List.generate(
      7,
      (i) => DateTime(today.year, today.month, today.day - 6 + i),
    );
    return _Surface(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        child: Column(
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final heading = Row(
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      color: ProgressPalette.purple,
                      size: 25,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        text('Günlük öğrenme serisi', 'Daily learning streak'),
                        style: const TextStyle(
                          color: ProgressPalette.purple,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                );
                final action = TextButton(
                  key: const ValueKey('progress-continue'),
                  onPressed: onContinue,
                  style: TextButton.styleFrom(
                    foregroundColor: ProgressPalette.purple,
                    backgroundColor: Colors.white.withValues(alpha: .55),
                    side: const BorderSide(color: Colors.white),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 6,
                    ),
                    minimumSize: const Size(0, 28),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        text('Seri ile devam', 'Keep it going'),
                        style: const TextStyle(fontSize: 10),
                      ),
                      const SizedBox(width: 3),
                      const Icon(Icons.chevron_right_rounded, size: 16),
                    ],
                  ),
                );
                if (constraints.maxWidth < 280 ||
                    MediaQuery.textScalerOf(context).scale(16) > 23) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      heading,
                      Align(alignment: Alignment.centerRight, child: action),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: heading),
                    const SizedBox(width: 6),
                    action,
                  ],
                );
              },
            ),
            const SizedBox(height: 6),
            LayoutBuilder(
              builder: (context, constraints) {
                final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
                final diameter = math.min(
                  constraints.maxWidth,
                  146.0 * math.max(1.0, scale),
                );
                return Semantics(
                  key: const ValueKey('progress-streak'),
                  label: text('Günlük öğrenme serisi', 'Daily learning streak'),
                  value: '$streak',
                  child: SizedBox(
                    width: double.infinity,
                    height: diameter + 12,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const Positioned(
                          left: 35,
                          top: 30,
                          child: Icon(
                            Icons.auto_awesome_rounded,
                            color: Color(0xFFB6A1FF),
                            size: 19,
                          ),
                        ),
                        const Positioned(
                          right: 30,
                          top: 45,
                          child: Icon(
                            Icons.auto_awesome_rounded,
                            color: Color(0xFFAD7CF6),
                            size: 17,
                          ),
                        ),
                        Container(
                          width: diameter,
                          height: diameter,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFFFEFDFF), Color(0xFFECE7FF)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFFA78BEA,
                                ).withValues(alpha: .17),
                                blurRadius: 18,
                                offset: const Offset(0, 9),
                              ),
                            ],
                          ),
                          child: CustomPaint(
                            painter: _StreakRing((streak / 7).clamp(0, 1)),
                            child: Padding(
                              padding: const EdgeInsets.all(15),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ShaderMask(
                                    shaderCallback: (rect) =>
                                        const LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Color(0xFFB674FF),
                                            Color(0xFF6531E5),
                                          ],
                                        ).createShader(rect),
                                    child: const Icon(
                                      Icons.local_fire_department_rounded,
                                      size: 34,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    '$streak',
                                    style: const TextStyle(
                                      color: ProgressPalette.ink,
                                      fontSize: 36,
                                      height: 1.1,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -1,
                                    ),
                                  ),
                                  Text(
                                    text(
                                      'günlük öğrenme serisi',
                                      'day learning streak',
                                    ),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: ProgressPalette.ink,
                                      fontSize: 10,
                                      height: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            Row(
              children: week.map((day) {
                final done = dates.contains(day.dateKey);
                return Expanded(
                  child: Semantics(
                    key: ValueKey('progress-day-${day.dateKey}'),
                    label: day.dateKey,
                    value: done
                        ? text('Öğrenildi', 'Learned')
                        : text('Henüz öğrenilmedi', 'No learning recorded'),
                    child: ExcludeSemantics(
                      child: Column(
                        children: [
                          Container(
                            width: 21,
                            height: 21,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: done
                                  ? null
                                  : Colors.white.withValues(alpha: .8),
                              gradient: done
                                  ? const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFF7560FF),
                                        Color(0xFF8131DA),
                                      ],
                                    )
                                  : null,
                              border: done
                                  ? null
                                  : Border.all(
                                      color: const Color(0xFFD2C7EE),
                                      width: 2,
                                    ),
                            ),
                            child: done
                                ? const Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                    size: 17,
                                  )
                                : null,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${day.day}',
                            style: const TextStyle(
                              color: ProgressPalette.ink,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _StreakRing extends CustomPainter {
  const _StreakRing(this.progress);
  final double progress;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(2.5);
    canvas.drawOval(
      rect,
      Paint()
        ..color = Colors.white.withValues(alpha: .7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        Paint()
          ..shader = const SweepGradient(
            colors: [Color(0xFFA99BFF), Color(0xFF572AE9)],
          ).createShader(rect)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 5,
      );
    }
  }

  @override
  bool shouldRepaint(_StreakRing oldDelegate) =>
      oldDelegate.progress != progress;
}

class ProgressLibraryCard extends StatelessWidget {
  const ProgressLibraryCard({
    super.key,
    required this.learning,
    required this.onTap,
  });
  final LearningState learning;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => _Surface(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(17),
              gradient: const LinearGradient(
                colors: [Color(0xFFDAD6FF), Color(0xFFF1E7FF)],
              ),
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              color: Color(0xFF7652F4),
              size: 35,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  learning.text(
                    '${learning.learned.length} kelime öğrendin',
                    '${learning.learned.length} words learned',
                  ),
                  style: const TextStyle(
                    color: ProgressPalette.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  learning.text(
                    '${learning.favorites.length} favori · ${learning.words.length} kelimelik başlangıç kütüphanesi',
                    '${learning.favorites.length} favorites · ${learning.words.length} words in the starter library',
                  ),
                  style: const TextStyle(
                    color: ProgressPalette.muted,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.chevron_right_rounded,
            color: ProgressPalette.purple,
            size: 24,
          ),
        ],
      ),
    ),
  );
}

class ProgressLevelCard extends StatelessWidget {
  const ProgressLevelCard({
    super.key,
    required this.level,
    required this.colorIndex,
    required this.learned,
    required this.total,
    required this.tooltip,
    required this.onTap,
  });
  final String level, tooltip;
  final int colorIndex, learned, total;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    const accents = [
      Color(0xFFCCDFFF),
      Color(0xFFBFEFFF),
      Color(0xFFECD0FF),
      Color(0xFFFFDDDE),
      Color(0xFFFFE4BC),
    ];
    return Semantics(
      label: '$level, $learned / $total',
      button: onTap != null,
      child: Tooltip(
        message: tooltip,
        child: _Surface(
          onTap: onTap,
          accent: accents[colorIndex % accents.length],
          child: Padding(
            padding: const EdgeInsets.fromLTRB(17, 10, 13, 14),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: accents[colorIndex % accents.length].withValues(
                          alpha: .65,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        level,
                        style: const TextStyle(
                          color: Color(0xFF5730CE),
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '$learned / $total',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: ProgressPalette.ink,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: .5),
                        border: Border.all(color: Colors.white),
                      ),
                      child: const Icon(
                        Icons.chevron_right_rounded,
                        color: ProgressPalette.purple,
                        size: 23,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : learned / total,
                    minHeight: 9,
                    color: const Color(0xFF965DFF),
                    backgroundColor: const Color(0xFFE3DDFC),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
