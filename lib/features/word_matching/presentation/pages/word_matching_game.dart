import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:wordly/app/theme/text_styles.dart';
import '../../domain/entities/word_match_pair.dart';
import '../../domain/entities/word_matching_session.dart';
import '../widgets/word_matching_success.dart';

const _ink = Color(0xFF21194D);
const _purple = Color(0xFF7945FF);
const _colors = [
  Color(0xFFFF56C6),
  Color(0xFF5572FF),
  Color(0xFF9747FF),
  Color(0xFFFF56C6),
  Color(0xFF9A4DFF),
  Color(0xFF5274FF),
];

class WordMatchingGame extends StatefulWidget {
  const WordMatchingGame({
    super.key,
    required this.pairs,
    required this.turkish,
  });
  final List<WordMatchPair> pairs;
  final bool turkish;

  @override
  State<WordMatchingGame> createState() => _WordMatchingGameState();
}

class _WordMatchingGameState extends State<WordMatchingGame> {
  late final WordMatchingSession _session;
  int _elapsed = 0, _roundTick = 0;
  Timer? _timer;
  int? _selected, _panSource;
  Offset? _drag;

  String t(String tr, String en) => widget.turkish ? tr : en;

  @override
  void initState() {
    super.initState();
    _session = WordMatchingSession(widget.pairs);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && !_session.isComplete) {
        setState(() => _elapsed = timer.tick - _roundTick);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _connect(int right) {
    final source = _selected;
    if (source == null || _session.isComplete) return;
    setState(() {
      _session.connect(source, right);
      _selected = null;
      _drag = null;
    });
  }

  void _nextRound() {
    setState(() {
      _session.nextRound();
      _selected = null;
      _drag = null;
      _elapsed = 0;
      _roundTick = _timer?.tick ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final seconds = _elapsed;
    final time =
        '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
    return Scaffold(
      key: const ValueKey('word-matching-game'),
      backgroundColor: const Color(0xFFF8F7FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F7FF),
        surfaceTintColor: Colors.transparent,
        foregroundColor: _ink,
        centerTitle: true,
        leading: IconButton(
          tooltip: t('Geri', 'Back'),
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.chevron_left_rounded, size: 30),
        ),
        title: Text(
          t('Kelime Eşleştirme', 'Word Matching'),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            fontFamily: AppTextStyles.pageTitle.fontFamily,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: _session.isComplete
                ? WordMatchingSuccess(
                    turkish: widget.turkish,
                    time: time,
                    correct: _session.left.length,
                    total: _session.left.length,
                    onNext: _nextRound,
                  )
                : LayoutBuilder(
                    builder: (context, viewport) {
                      final scale =
                          MediaQuery.textScalerOf(context).scale(16) / 16;
                      final rowHeight = math.max(70.0, 58 * scale);
                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: math.max(0, viewport.maxHeight - 32),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          child: LinearProgressIndicator(
                                            key: const ValueKey(
                                              'matching-progress',
                                            ),
                                            value: _session.left.isEmpty
                                                ? 0
                                                : _session.links.length /
                                                      _session.left.length,
                                            minHeight: 10,
                                            backgroundColor: const Color(
                                              0xFFE9E6FF,
                                            ),
                                            color: const Color(0xFF9C82FF),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        '${_session.links.length}/${_session.left.length}',
                                        style: TextStyle(
                                          color: Color(0xFF8175C5),
                                          fontWeight: FontWeight.w700,
                                          fontFamily: AppTextStyles
                                              .pageTitle
                                              .fontFamily,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 24),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFEEE8FF),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.timer_outlined,
                                          color: _purple,
                                          size: 29,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Align(
                                          alignment: Alignment.centerLeft,
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              time,
                                              key: const ValueKey(
                                                'matching-timer',
                                              ),
                                              style: TextStyle(
                                                color: _ink,
                                                fontSize: 23,
                                                fontWeight: FontWeight.w800,
                                                fontFamily: AppTextStyles
                                                    .pageTitle
                                                    .fontFamily,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Transform.rotate(
                                        angle: .15,
                                        child: Container(
                                          width: 18,
                                          height: 18,
                                          color: const Color(0xFFE8ECFF),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 26),
                                  LayoutBuilder(
                                    builder: (context, constraints) {
                                      final width = constraints.maxWidth;
                                      final cardWidth = width * .42;
                                      final height =
                                          _session.left.length * rowHeight;
                                      int? rowAt(Offset point, bool right) {
                                        if (point.dy < 0 ||
                                            point.dy >= height) {
                                          return null;
                                        }
                                        if (right
                                            ? point.dx < width - cardWidth ||
                                                  point.dx > width
                                            : point.dx < 0 ||
                                                  point.dx > cardWidth) {
                                          return null;
                                        }
                                        final row = (point.dy / rowHeight)
                                            .floor();
                                        return point.dy % rowHeight <=
                                                rowHeight - 12
                                            ? row
                                            : null;
                                      }

                                      return GestureDetector(
                                        onPanDown: (event) {
                                          _panSource = rowAt(
                                            event.localPosition,
                                            false,
                                          );
                                        },
                                        onPanStart: _session.isComplete
                                            ? null
                                            : (event) {
                                                final row = _panSource;
                                                if (row != null) {
                                                  setState(() {
                                                    _selected = row;
                                                    _drag = event.localPosition;
                                                  });
                                                }
                                              },
                                        onPanUpdate: (event) {
                                          if (_selected != null) {
                                            setState(
                                              () => _drag = event.localPosition,
                                            );
                                          }
                                        },
                                        onPanEnd: (_) {
                                          final target = _drag == null
                                              ? null
                                              : rowAt(_drag!, true);
                                          if (target != null) _connect(target);
                                          if (_drag != null) {
                                            setState(() => _drag = null);
                                          }
                                        },
                                        onPanCancel: () =>
                                            setState(() => _drag = null),
                                        child: SizedBox(
                                          height: height,
                                          child: Stack(
                                            children: [
                                              for (
                                                var i = 0;
                                                i < _session.left.length;
                                                i++
                                              ) ...[
                                                Positioned(
                                                  left: 0,
                                                  top: i * rowHeight,
                                                  width: cardWidth,
                                                  height: rowHeight - 12,
                                                  child: _card(i, false),
                                                ),
                                                Positioned(
                                                  right: 0,
                                                  top: i * rowHeight,
                                                  width: cardWidth,
                                                  height: rowHeight - 12,
                                                  child: _card(i, true),
                                                ),
                                              ],
                                              Positioned.fill(
                                                child: IgnorePointer(
                                                  child: CustomPaint(
                                                    painter: _Connections(
                                                      links: Map.of(
                                                        _session.links,
                                                      ),
                                                      rowHeight: rowHeight,
                                                      cardWidth: cardWidth,
                                                      selected: _selected,
                                                      drag: _drag,
                                                      wrong: _session
                                                          .incorrectSources,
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
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 20),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (_session.checked)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 12,
                                        ),
                                        child: Text(
                                          t(
                                            'Kırmızı bağlantıları düzeltip tekrar kontrol et.',
                                            'Fix the red connections and check again.',
                                          ),
                                          key: const ValueKey(
                                            'matching-result',
                                          ),
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: Color(0xFFC64064),
                                            fontWeight: FontWeight.w600,
                                            fontFamily: AppTextStyles
                                                .pageTitle
                                                .fontFamily,
                                          ),
                                        ),
                                      ),
                                    SizedBox(
                                      height: 58,
                                      child: FilledButton(
                                        key: const ValueKey(
                                          'check-word-matches',
                                        ),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: _purple,
                                          foregroundColor: Colors.white,
                                          disabledBackgroundColor: const Color(
                                            0xFFE8DFFF,
                                          ),
                                          disabledForegroundColor: const Color(
                                            0xFFAB8AE8,
                                          ),
                                          textStyle: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                            fontFamily: AppTextStyles
                                                .pageTitle
                                                .fontFamily,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              19,
                                            ),
                                          ),
                                        ),
                                        onPressed: _session.canCheck
                                            ? () => setState(_session.check)
                                            : null,
                                        child: Text(t('Kontrol Et', 'Check')),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }

  Widget _card(int index, bool right) {
    final source = right
        ? _session.links.entries.where((e) => e.value == index).firstOrNull?.key
        : index;
    final linked = right ? source != null : _session.links.containsKey(index);
    final wrong = source != null && _session.isIncorrectLink(source);
    final selected = !right && _selected == index;
    final color = wrong
        ? const Color(0xFFEF5879)
        : right
        ? const Color(0xFF09C68A)
        : _colors[index % _colors.length];
    final text = right
        ? _session.right[index].turkish
        : _session.left[index].english;
    return Semantics(
      selected: selected || linked,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          key: ValueKey(
            'match-${right ? 'right' : 'left'}-${right ? _session.right[index].id : _session.left[index].id}',
          ),
          borderRadius: BorderRadius.circular(16),
          onTap: _session.isComplete
              ? null
              : () {
                  if (right) {
                    _connect(index);
                  } else {
                    setState(() {
                      _selected = _selected == index ? null : index;
                      _session.clearCheck();
                    });
                  }
                },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected
                    ? color
                    : wrong
                    ? color.withValues(alpha: .5)
                    : Colors.transparent,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF9383D9).withValues(alpha: .04),
                  blurRadius: 16,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                if (right) ...[_dot(color), const SizedBox(width: 8)],
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      color: _ink,
                      fontSize: 14,
                      height: 1.25,
                      fontWeight: FontWeight.w600,
                      fontFamily: AppTextStyles.pageTitle.fontFamily,
                    ),
                  ),
                ),
                if (!right) ...[const SizedBox(width: 8), _dot(color)],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dot(Color color) => Container(
    width: 9,
    height: 9,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class _Connections extends CustomPainter {
  _Connections({
    required this.links,
    required this.rowHeight,
    required this.cardWidth,
    required this.selected,
    required this.drag,
    required this.wrong,
  });
  final Map<int, int> links;
  final double rowHeight, cardWidth;
  final int? selected;
  final Offset? drag;
  final Set<int> wrong;

  @override
  void paint(Canvas canvas, Size size) {
    void line(int source, Offset end, Color color) {
      final start = Offset(
        cardWidth - 15,
        source * rowHeight + (rowHeight - 12) / 2,
      );
      final bend = (size.width - 2 * cardWidth) * .65;
      canvas.drawPath(
        Path()
          ..moveTo(start.dx, start.dy)
          ..cubicTo(
            start.dx + bend,
            start.dy,
            end.dx - bend,
            end.dy,
            end.dx,
            end.dy,
          ),
        Paint()
          ..color = color
          ..strokeWidth = 2.2
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    }

    for (final link in links.entries) {
      line(
        link.key,
        Offset(
          size.width - cardWidth + 15,
          link.value * rowHeight + (rowHeight - 12) / 2,
        ),
        wrong.contains(link.key)
            ? const Color(0xFFEF5879)
            : _colors[link.key % _colors.length],
      );
    }
    if (selected != null && drag != null) {
      line(selected!, drag!, _colors[selected! % _colors.length]);
    }
  }

  @override
  bool shouldRepaint(_Connections oldDelegate) => true;
}
