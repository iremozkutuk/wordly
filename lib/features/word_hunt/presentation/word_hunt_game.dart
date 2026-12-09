import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/material.dart';
import '../../words/domain/word.dart';
import '../domain/word_hunt_round.dart';
import 'word_hunt_surface.dart';
import '../../home/data/pronunciation_service.dart';
import '../../../core/widgets/page_frame.dart';

class WordHuntGame extends StatefulWidget {
  const WordHuntGame({
    super.key,
    required this.words,
    required this.learnerLevel,
    required this.turkish,
  });
  final List<Word> words;
  final String learnerLevel;
  final bool turkish;
  @override
  State<WordHuntGame> createState() => _WordHuntGameState();
}

class _WordHuntGameState extends State<WordHuntGame>
    with WidgetsBindingObserver {
  final _random = math.Random();
  final _usedSeeds = <String>{};
  final _found = <String>{};
  final _chosen = <int>[];
  List<String> _letters = [];
  WordHuntRound? _round;
  Timer? _timer, _tapCheckTimer;
  int _elapsed = 0, _score = 0, _level = 1;
  bool _paused = false;
  String? _feedback;
  String? _hintAnswer, _hintMeaning;
  bool _hintRevealed = false;
  final _hintHistory = <String>{};
  bool _error = false;
  String t(String tr, String en) => widget.turkish ? tr : en;
  bool get _complete => _round != null && _found.length >= _round!.goal;
  String get _candidate => _chosen.map((i) => _letters[i]).join();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _newRound();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && !_paused && !_complete && _round != null) {
        setState(() => _elapsed++);
      }
    });
  }

  void _newRound() {
    _tapCheckTimer?.cancel();
    _round = WordHuntRound.create(
      words: widget.words,
      learnerLevel: widget.learnerLevel,
      level: _level,
      excludedSeeds: _usedSeeds,
      random: _random,
    );
    if (_round != null) _usedSeeds.add(_round!.seed);
    _letters = _round?.seed.split('') ?? [];
    _letters.shuffle(_random);
    _chosen.clear();
    _found.clear();
    _feedback = null;
    _hintAnswer = null;
    _hintMeaning = null;
    _hintRevealed = false;
    _hintHistory.clear();
    _elapsed = 0;
    _error = false;
  }

  void _select(int index) {
    if (_complete || _paused || _chosen.contains(index)) return;
    _tapCheckTimer?.cancel();
    setState(() {
      _chosen.add(index);
      _feedback = null;
    });
  }

  void _scheduleTapCheck() {
    _tapCheckTimer?.cancel();
    final round = _round;
    if (_paused || _complete || round == null || _chosen.length < 3) return;

    final candidate = _candidate;
    if (!round.accepts(candidate) &&
        round.answers.any((word) => word.startsWith(candidate))) {
      return;
    }

    _tapCheckTimer = Timer(const Duration(milliseconds: 700), () {
      if (mounted) _check();
    });
  }

  void _tapSelect(int index) {
    if (_complete || _paused) return;
    _select(index);
    _scheduleTapCheck();
  }

  void _finishSelection() {
    _tapCheckTimer?.cancel();
    if (_paused || _complete || _chosen.isEmpty) return;
    if (_chosen.length < 3) {
      setState(() {
        _chosen.clear();
        _feedback = t('En az 3 harf seçmelisin.', 'Choose at least 3 letters.');
        _error = true;
      });
      return;
    }
    _check();
  }

  void _cancelSelection() {
    _tapCheckTimer?.cancel();
    if (_chosen.isNotEmpty) setState(_chosen.clear);
  }

  void _check() {
    _tapCheckTimer?.cancel();
    if (_paused || _complete || _candidate.length < 3) return;
    final word = _candidate;
    setState(() {
      if (_found.contains(word)) {
        _feedback = t(
          'Bu kelimeyi zaten buldun.',
          'You already found this word.',
        );
        _error = true;
      } else if (!_round!.accepts(word)) {
        _feedback = t(
          'Bu kelime listede yok. Başka bir kelime dene.',
          'This word is not in the list. Try another word.',
        );
        _error = true;
      } else {
        _found.add(word);
        if (word == _hintAnswer) {
          _hintAnswer = null;
          _hintMeaning = null;
          _hintRevealed = false;
        }
        _score += 10;
        _error = false;
        _feedback = _complete
            ? t(
                'Harika! Bu seviyeyi tamamladın.',
                'Great! You completed this level.',
              )
            : t('Doğru kelime! +10 puan', 'Correct word! +10 points');
      }
      _chosen.clear();
    });
  }

  void _help() {
    if (_complete || _paused || _round == null) return;
    setState(() {
      if (_hintAnswer != null && !_hintRevealed) {
        _hintRevealed = true;
        return;
      }
      final remaining = _round!.answers
          .where((word) => !_found.contains(word))
          .toList();
      var choices = remaining
          .where((word) => !_hintHistory.contains(word))
          .toList();
      if (choices.isEmpty) {
        _hintHistory.clear();
        choices = remaining.where((word) => word != _hintAnswer).toList();
        if (choices.isEmpty) choices = remaining;
      }
      if (choices.isEmpty) return;
      choices.shuffle(_random);
      _hintAnswer = choices.first;
      _hintHistory.add(_hintAnswer!);
      _hintMeaning = widget.words
          .where(
            (word) =>
                word.english.trim().toLowerCase() == _hintAnswer &&
                word.turkish.trim().isNotEmpty,
          )
          .firstOrNull
          ?.turkish
          .trim();
      _hintRevealed = false;
    });
  }

  Widget _helpPanel() => Container(
    key: const ValueKey('hunt-help-panel'),
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFE6DEFF)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_hintAnswer != null) ...[
          Semantics(
            liveRegion: true,
            child: Text(
              _hintMeaning?.isNotEmpty == true
                  ? _hintMeaning!
                  : t(
                      'İlk harfi: ${_hintAnswer![0].toUpperCase()}',
                      'First letter: ${_hintAnswer![0].toUpperCase()}',
                    ),
              key: const ValueKey('hunt-help-meaning'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: huntInk,
                fontSize: 17,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            t(
              '${_hintAnswer!.length} harfli bir kelime',
              'A ${_hintAnswer!.length}-letter word',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(color: huntMuted, fontSize: 14),
          ),
          if (_hintRevealed) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      _hintAnswer!,
                      key: const ValueKey('hunt-help-word'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: huntPurple,
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  key: const ValueKey('speak-hunt-help'),
                  tooltip: t('Kelimeyi dinle', 'Listen to the word'),
                  onPressed: () => runAction(
                    context,
                    () => const PronunciationService().speak(_hintAnswer!),
                  ),
                  icon: const Icon(Icons.volume_up_rounded, color: huntPurple),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
        ],
        TextButton(
          key: const ValueKey('hunt-help'),
          onPressed: _help,
          style: TextButton.styleFrom(
            foregroundColor: huntPurple,
            backgroundColor: const Color(0xFFF2EDFF),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lightbulb_outline_rounded, size: 22),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  _hintAnswer == null
                      ? t('Yardım al', 'Get a hint')
                      : !_hintRevealed
                      ? t('Kelimeyi göster', 'Show the word')
                      : t('Başka ipucu', 'Another hint'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _paused = state != AppLifecycleState.resumed;
    if (_paused) _cancelSelection();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tapCheckTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final time =
        '${(_elapsed ~/ 60).toString().padLeft(2, '0')}:${(_elapsed % 60).toString().padLeft(2, '0')}';
    return WordHuntSurface(
      pageKey: const ValueKey('word-hunt-game'),
      turkish: widget.turkish,
      body: _round == null
          ? Center(
              child: Text(
                t(
                  'Bu oyun için uygun kelime bulunamadı.',
                  'No suitable words available.',
                ),
              ),
            )
          : LayoutBuilder(
              builder: (context, viewport) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: math.max(0, viewport.maxHeight - 26),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFEEE8FF),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.timer_outlined,
                                    color: huntPurple,
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        time,
                                        key: const ValueKey('hunt-timer'),
                                        style: const TextStyle(
                                          color: huntInk,
                                          fontSize: 23,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF0ECFF),
                                        borderRadius: BorderRadius.circular(17),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            t('Puan', 'Score'),
                                            style: const TextStyle(
                                              color: huntMuted,
                                              fontSize: 16,
                                            ),
                                          ),
                                          const SizedBox(width: 7),
                                          const Icon(
                                            Icons.star_rounded,
                                            color: Color(0xFFFFBF35),
                                            size: 24,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '$_score',
                                            key: const ValueKey('hunt-score'),
                                            style: const TextStyle(
                                              color: huntInk,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 17,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            _LetterWheel(
                              letters: _letters,
                              chosen: List.of(_chosen),
                              enabled: !_complete && !_paused,
                              onSelect: _select,
                              onTapSelect: _tapSelect,
                              onPauseTapCheck: () => _tapCheckTimer?.cancel(),
                              onResumeTapCheck: _scheduleTapCheck,
                              onFinish: _finishSelection,
                              onCancel: _cancelSelection,
                              shuffleTooltip: t(
                                'Harfleri karıştır',
                                'Shuffle letters',
                              ),
                              onShuffle: () => setState(() {
                                _tapCheckTimer?.cancel();
                                _letters.shuffle(_random);
                                _chosen.clear();
                              }),
                            ),
                            if (_chosen.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        _candidate.toUpperCase(),
                                        key: const ValueKey('hunt-candidate'),
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: huntPurple,
                                          fontSize: 22,
                                          letterSpacing: 3,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      key: const ValueKey('erase-hunt-letter'),
                                      tooltip: t(
                                        'Son harfi sil',
                                        'Remove last letter',
                                      ),
                                      onPressed: () {
                                        setState(() => _chosen.removeLast());
                                        _scheduleTapCheck();
                                      },
                                      icon: const Icon(
                                        Icons.backspace_outlined,
                                        color: huntMuted,
                                        size: 21,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final chipWidth =
                                    (constraints.maxWidth - 24) / 4;
                                return Wrap(
                                  spacing: 8,
                                  runSpacing: 9,
                                  children: [
                                    for (final word in _found)
                                      Container(
                                        key: ValueKey('hunt-found-$word'),
                                        width: chipWidth,
                                        constraints: const BoxConstraints(
                                          minHeight: 35,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 5,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFBDF4DE),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Text(
                                          word,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: Color(0xFF24756C),
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    for (
                                      var i = _found.length;
                                      i < _round!.goal;
                                      i++
                                    )
                                      Container(
                                        width: chipWidth,
                                        height: 35,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEDEBFC),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: List.generate(
                                            3,
                                            (_) => Container(
                                              width: 7,
                                              height: 7,
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 3,
                                                  ),
                                              decoration: const BoxDecoration(
                                                color: Color(0xFFD0CBEF),
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                            if (_feedback != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Semantics(
                                  liveRegion: true,
                                  child: Text(
                                    _feedback!,
                                    key: const ValueKey('hunt-feedback'),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: _error
                                          ? const Color(0xFFC95878)
                                          : const Color(0xFF129E73),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            if (_complete)
                              Padding(
                                padding: const EdgeInsets.only(top: 20),
                                child: HuntButton(
                                  key: const ValueKey('next-hunt-level'),
                                  label: _level == 10
                                      ? t('Tekrar Oyna', 'Play Again')
                                      : t('Sonraki Seviye', 'Next Level'),
                                  onPressed: () => setState(() {
                                    if (_level == 10) {
                                      _level = 1;
                                      _score = 0;
                                      _usedSeeds.clear();
                                    } else {
                                      _level++;
                                    }
                                    _newRound();
                                  }),
                                ),
                              ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEEECFF),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(7),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.lightbulb_rounded,
                                      color: Color(0xFFFFCD49),
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          t('İpucu', 'Hint'),
                                          style: const TextStyle(
                                            color: huntInk,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          t(
                                            'En az 3 harfi birleştirip bırak; kelime otomatik kontrol edilir. Her harf kutusunu bir kez kullanabilirsin.',
                                            'Connect at least 3 letters and release to check the word. Each letter tile can be used once.',
                                          ),
                                          style: const TextStyle(
                                            color: huntMuted,
                                            fontSize: 14,
                                            height: 1.35,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!_complete) _helpPanel(),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _LetterWheel extends StatefulWidget {
  const _LetterWheel({
    required this.letters,
    required this.chosen,
    required this.enabled,
    required this.onSelect,
    required this.onTapSelect,
    required this.onPauseTapCheck,
    required this.onResumeTapCheck,
    required this.onFinish,
    required this.onCancel,
    required this.onShuffle,
    required this.shuffleTooltip,
  });
  final List<String> letters;
  final List<int> chosen;
  final bool enabled;
  final ValueChanged<int> onSelect, onTapSelect;
  final VoidCallback onPauseTapCheck, onResumeTapCheck, onFinish, onCancel;
  final VoidCallback onShuffle;
  final String shuffleTooltip;

  @override
  State<_LetterWheel> createState() => _LetterWheelState();
}

class _LetterWheelState extends State<_LetterWheel> {
  bool _dragging = false;
  List<String> get letters => widget.letters;
  List<int> get chosen => widget.chosen;
  bool get enabled => widget.enabled;
  ValueChanged<int> get onSelect => widget.onSelect;
  ValueChanged<int> get onTapSelect => widget.onTapSelect;
  VoidCallback get onShuffle => widget.onShuffle;
  VoidCallback get onFinish => widget.onFinish;
  VoidCallback get onCancel => widget.onCancel;
  String get shuffleTooltip => widget.shuffleTooltip;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final diameter = math.min(constraints.maxWidth, 300.0);
      final tile = (diameter * .20).clamp(44.0, 60.0);
      final radius = (diameter - tile) / 2 - 7;
      final center = Offset(diameter / 2, diameter / 2);
      final positions = List.generate(letters.length, (i) {
        final angle = -math.pi / 2 + i * 2 * math.pi / letters.length;
        return center + Offset(math.cos(angle), math.sin(angle)) * radius;
      });
      void touch(Offset point) {
        if (!enabled) return;
        for (var i = 0; i < positions.length; i++) {
          if ((positions[i] - point).distance <= tile / 2) {
            onSelect(i);
            break;
          }
        }
      }

      return Center(
        child: GestureDetector(
          dragStartBehavior: DragStartBehavior.down,
          onPanDown: enabled ? (_) => widget.onPauseTapCheck() : null,
          onPanStart: enabled
              ? (event) {
                  _dragging = true;
                  widget.onPauseTapCheck();
                  touch(event.localPosition);
                }
              : null,
          onPanUpdate: enabled ? (e) => touch(e.localPosition) : null,
          onPanEnd: enabled
              ? (_) {
                  _dragging = false;
                  onFinish();
                }
              : null,
          onPanCancel: () {
            if (_dragging) {
              _dragging = false;
              onCancel();
            } else if (enabled) {
              widget.onResumeTapCheck();
            }
          },
          child: SizedBox(
            width: diameter,
            height: diameter,
            child: Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [Color(0xFFECE5FF), huntBackground],
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _LetterPath(
                        chosen.map((i) => positions[i]).toList(),
                      ),
                    ),
                  ),
                ),
                for (var i = 0; i < letters.length; i++)
                  Positioned(
                    left: positions[i].dx - tile / 2,
                    top: positions[i].dy - tile / 2,
                    width: tile,
                    height: tile,
                    child: Semantics(
                      selected: chosen.contains(i),
                      child: FilledButton(
                        key: ValueKey('hunt-letter-$i'),
                        style: FilledButton.styleFrom(
                          padding: EdgeInsets.zero,
                          backgroundColor: chosen.contains(i)
                              ? huntPurple
                              : Colors.white,
                          disabledBackgroundColor: chosen.contains(i)
                              ? huntPurple
                              : Colors.white,
                          foregroundColor: huntInk,
                          disabledForegroundColor: chosen.contains(i)
                              ? Colors.white
                              : huntInk,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(tile * .36),
                          ),
                          elevation: 3,
                          shadowColor: const Color(
                            0xFFCEBDF3,
                          ).withValues(alpha: .3),
                        ),
                        onPressed: enabled && !chosen.contains(i)
                            ? () => onTapSelect(i)
                            : null,
                        child: FittedBox(
                          child: Text(
                            letters[i].toUpperCase(),
                            style: const TextStyle(
                              fontSize: 29,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: center.dx - 31,
                  top: center.dy - 31,
                  width: 62,
                  height: 62,
                  child: IconButton(
                    key: const ValueKey('shuffle-hunt-letters'),
                    tooltip: shuffleTooltip,
                    onPressed: enabled ? onShuffle : null,
                    style: IconButton.styleFrom(
                      backgroundColor: huntPurple,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFFBEA8F2),
                      disabledForegroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.shuffle_rounded, size: 29),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _LetterPath extends CustomPainter {
  const _LetterPath(this.points);
  final List<Offset> points;
  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = huntPurple.withValues(alpha: .35)
        ..strokeWidth = 7
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_LetterPath oldDelegate) => true;
}
