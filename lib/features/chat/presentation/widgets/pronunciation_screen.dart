import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../data/voice_input_service.dart';
import 'robot_avatar.dart';

/// Listening is local. Only a reviewed transcript is submitted for tips.
class PronunciationScreen extends StatefulWidget {
  const PronunciationScreen({
    super.key,
    required this.voice,
    required this.turkish,
    required this.onSpeak,
  });
  final VoiceInputService voice;
  final bool turkish;
  final Future<void> Function(String) onSpeak;
  @override
  State<PronunciationScreen> createState() => _PronunciationScreenState();
}

class _PronunciationScreenState extends State<PronunciationScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _animation;
  final _transcript = TextEditingController();
  bool _starting = false, _stopping = false, _finished = false, _failed = false;
  double _level = 0;
  int _question = 0;
  bool _completed = false;
  static const _questions = [
    'What do you like to do in your free time?',
    'What is your favorite food?',
    'Tell me about your best friend.',
    'What do you usually do in the morning?',
    'Where would you like to travel?',
    'What kind of music do you enjoy?',
    'Describe your favorite place.',
    'What did you do yesterday?',
    'What would you like to learn next?',
    'What are your plans for tomorrow?',
  ];
  String t(String tr, String en) => widget.turkish ? tr : en;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _animation.stop();
    } else if (widget.voice.listening) {
      _animation.repeat();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_starting && !widget.voice.listening) return;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached ||
        (state == AppLifecycleState.inactive && !_starting)) {
      widget.voice.cancel();
      _finish();
    }
  }

  void _finish({bool failed = false}) {
    if (!mounted) return;
    _animation.stop();
    setState(() {
      _finished = true;
      _starting = false;
      _failed = failed;
    });
  }

  Future<void> _start() async {
    widget.voice.cancel();
    _transcript.clear();
    setState(() {
      _starting = true;
      _finished = false;
      _failed = false;
      _level = 0;
    });
    if (!MediaQuery.disableAnimationsOf(context)) _animation.repeat();
    try {
      await widget.voice.start(
        onText: (text) {
          if (!mounted || _finished) return;
          final value = text.length > 500 ? text.substring(0, 500) : text;
          _transcript.value = TextEditingValue(
            text: value,
            selection: TextSelection.collapsed(offset: value.length),
          );
        },
        onSoundLevel: (level) {
          if (mounted && !_finished) {
            setState(() => _level = ((level + 2) / 12).clamp(0, 1));
          }
        },
        onStatus: () {
          if (mounted && !_starting && !_stopping && !widget.voice.listening) {
            _finish();
          }
        },
        onError: () => _finish(failed: true),
      );
      if (!mounted) return;
      setState(() => _starting = false);
      if (!widget.voice.listening && !_finished) _finish();
    } catch (_) {
      _finish(failed: true);
    }
  }

  Future<void> _stop() async {
    if (_stopping) return;
    setState(() => _stopping = true);
    try {
      await widget.voice.stop();
      _finish();
    } catch (_) {
      _finish(failed: true);
    } finally {
      if (mounted) setState(() => _stopping = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.voice.cancel();
    _animation.dispose();
    _transcript.dispose();
    super.dispose();
  }

  void _next() {
    widget.voice.cancel();
    FocusManager.instance.primaryFocus?.unfocus();
    _animation.stop();
    _transcript.clear();
    setState(() {
      if (_question == _questions.length - 1) {
        _completed = true;
      } else {
        _question++;
      }
      _finished = false;
      _failed = false;
      _level = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xFFF4EFFC) : const Color(0xFF252047);
    final muted = dark ? const Color(0xFFB8ADD3) : const Color(0xFF9C90BC);
    final card = dark
        ? const Color(0xFF2D2540)
        : Colors.white.withValues(alpha: .9);
    final listening = widget.voice.listening && !_finished;
    return Scaffold(
      key: const ValueKey('pronunciation-screen'),
      backgroundColor: dark ? const Color(0xFF211B32) : const Color(0xFFF5F2FF),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: dark
                ? const [
                    Color(0xFF28213B),
                    Color(0xFF1D182D),
                    Color(0xFF312442),
                  ]
                : const [
                    Color(0xFFFAF9FF),
                    Color(0xFFF0ECFF),
                    Color(0xFFFAF8FF),
                  ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 56,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 45,
                                ),
                                child: Text(
                                  t('Konuşma Pratiği', 'Speaking Practice'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: ink,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: IconButton(
                                  tooltip: t(
                                    'Telaffuz çalışmasını kapat',
                                    'Close pronunciation practice',
                                  ),
                                  onPressed: () => Navigator.of(context).pop(),
                                  icon: Icon(
                                    Icons.chevron_left_rounded,
                                    size: 29,
                                    color: ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Semantics(
                                label: t(
                                  'Pratik ilerlemesi',
                                  'Practice progress',
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: (_question + 1) / _questions.length,
                                    minHeight: 10,
                                    color: const Color(0xFF927BFF),
                                    backgroundColor: dark
                                        ? const Color(0xFF45365D)
                                        : const Color(0xFFE8E1FF),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Text(
                              '${_question + 1}/${_questions.length}',
                              style: TextStyle(
                                color: ink,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        SizedBox(
                          height: 177,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 170,
                                height: 170,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(
                                    0xFFBBA7FF,
                                  ).withValues(alpha: dark ? .12 : .10),
                                ),
                              ),
                              Container(
                                width: 144,
                                height: 144,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(
                                    0xFFBBA7FF,
                                  ).withValues(alpha: dark ? .15 : .13),
                                ),
                              ),
                              const RobotAvatar(
                                pose: RobotPose.portrait,
                                width: 139,
                                height: 143,
                              ),
                              const Positioned(
                                left: 9,
                                bottom: 33,
                                child: _Sparkle(size: 20),
                              ),
                              const Positioned(
                                right: 10,
                                top: 46,
                                child: _Sparkle(size: 25),
                              ),
                            ],
                          ),
                        ),
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned(
                              left: 35,
                              top: -8,
                              child: Transform.rotate(
                                angle: math.pi / 4,
                                child: Container(
                                  width: 18,
                                  height: 18,
                                  color: card,
                                ),
                              ),
                            ),
                            Positioned(
                              right: 30,
                              bottom: -8,
                              child: Transform.rotate(
                                angle: math.pi / 4,
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  color: card,
                                ),
                              ),
                            ),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 20,
                              ),
                              decoration: BoxDecoration(
                                color: card,
                                borderRadius: BorderRadius.circular(28),
                              ),
                              child: Text.rich(
                                TextSpan(
                                  children: [
                                    const TextSpan(
                                      text: 'Let’s talk!\n',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    TextSpan(
                                      text: _completed
                                          ? 'Great practice! You’ve answered all ten questions. '
                                          : 'I’ll ask you some questions.\nYou can speak freely. ',
                                    ),
                                    WidgetSpan(
                                      alignment: PlaceholderAlignment.middle,
                                      child: Icon(
                                        _completed
                                            ? Icons.celebration_rounded
                                            : Icons.emoji_emotions_rounded,
                                        color: const Color(0xFFF5B94F),
                                        size: 18,
                                      ),
                                    ),
                                  ],
                                ),
                                style: TextStyle(
                                  color: ink,
                                  fontSize: 17,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                        Container(
                          width: double.infinity,
                          constraints: BoxConstraints(
                            minHeight: math.max(
                              300,
                              constraints.maxHeight - 440,
                            ),
                          ),
                          padding: const EdgeInsets.fromLTRB(20, 28, 20, 26),
                          decoration: BoxDecoration(
                            color: card,
                            borderRadius: BorderRadius.circular(32),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFFAB93EE,
                                ).withValues(alpha: .07),
                                blurRadius: 30,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: _completed
                              ? Column(
                                  children: [
                                    const Icon(
                                      Icons.task_alt_rounded,
                                      color: Color(0xFF8B71FC),
                                      size: 70,
                                    ),
                                    const SizedBox(height: 20),
                                    Text(
                                      t(
                                        'Harika iş çıkardın!',
                                        'You did great!',
                                      ),
                                      style: TextStyle(
                                        color: ink,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    FilledButton(
                                      onPressed: () => setState(() {
                                        _completed = false;
                                        _question = 0;
                                      }),
                                      child: Text(
                                        t('Yeniden çalış', 'Practice again'),
                                      ),
                                    ),
                                  ],
                                )
                              : Column(
                                  children: [
                                    Text(
                                      _questions[_question],
                                      key: const ValueKey(
                                        'pronunciation-question',
                                      ),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: ink,
                                        fontSize: 20,
                                        height: 1.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 32),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _wave(
                                            listening,
                                            reverse: false,
                                          ),
                                        ),
                                        const SizedBox(width: 7),
                                        _microphone(listening),
                                        const SizedBox(width: 7),
                                        Expanded(
                                          child: _wave(
                                            listening,
                                            reverse: true,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 23),
                                    Semantics(
                                      liveRegion: true,
                                      child: Text(
                                        _failed
                                            ? t(
                                                'Seni duyamadım',
                                                'I couldn’t hear you',
                                              )
                                            : _starting
                                            ? t(
                                                'Mikrofon hazırlanıyor…',
                                                'Preparing microphone…',
                                              )
                                            : listening
                                            ? t(
                                                'Wordly Dinliyor…',
                                                'Wordly is listening…',
                                              )
                                            : _finished
                                            ? t(
                                                'Birlikte çalışalım',
                                                'Let’s practice together',
                                              )
                                            : t(
                                                'Konuşmak için dokun',
                                                'Tap to speak',
                                              ),
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: muted,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                    if (_finished) ...[
                                      const SizedBox(height: 24),
                                      if (_failed)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 16,
                                          ),
                                          child: Text(
                                            t(
                                              'Mikrofon ve konuşma tanıma izinlerini kontrol et. İstersen yanıtını yazabilirsin.',
                                              'Check microphone and speech permissions, or type your answer.',
                                            ),
                                            style: TextStyle(
                                              color: muted,
                                              height: 1.5,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      TextField(
                                        key: const ValueKey(
                                          'pronunciation-transcript',
                                        ),
                                        controller: _transcript,
                                        minLines: 1,
                                        maxLines: 3,
                                        maxLength: 500,
                                        style: TextStyle(color: ink),
                                        decoration: InputDecoration(
                                          labelText: t(
                                            'Duyduğum ifade',
                                            'What I heard',
                                          ),
                                          hintText: t(
                                            'Yanıtını buraya yazabilirsin',
                                            'You can type your answer here',
                                          ),
                                          filled: true,
                                          fillColor: dark
                                              ? const Color(0xFF3B304C)
                                              : const Color(0xFFF7F4FF),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              18,
                                            ),
                                            borderSide: BorderSide.none,
                                          ),
                                        ),
                                      ),
                                      ValueListenableBuilder(
                                        valueListenable: _transcript,
                                        builder: (context, value, _) => Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            FilledButton(
                                              onPressed:
                                                  value.text.trim().isEmpty
                                                  ? null
                                                  : _next,
                                              child: Text(
                                                _question ==
                                                        _questions.length - 1
                                                    ? t(
                                                        'Pratiği tamamla',
                                                        'Finish practice',
                                                      )
                                                    : t(
                                                        'Sonraki soru',
                                                        'Next question',
                                                      ),
                                              ),
                                            ),
                                            TextButton(
                                              onPressed:
                                                  value.text.trim().isEmpty
                                                  ? null
                                                  : () => Navigator.of(
                                                      context,
                                                    ).pop(value.text.trim()),
                                              child: Text(
                                                t(
                                                  'Telaffuz ipuçlarını göster',
                                                  'Show pronunciation tips',
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      TextButton.icon(
                                        onPressed: () => widget.onSpeak(
                                          _questions[_question],
                                        ),
                                        icon: const Icon(
                                          Icons.volume_up_rounded,
                                        ),
                                        label: Text(
                                          t('Örneği dinle', 'Hear an example'),
                                        ),
                                      ),
                                      TextButton.icon(
                                        onPressed: _start,
                                        icon: const Icon(Icons.mic_rounded),
                                        label: Text(
                                          t('Tekrar dinle', 'Listen again'),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _wave(bool active, {required bool reverse}) => SizedBox(
    height: 56,
    child: AnimatedBuilder(
      animation: _animation,
      builder: (context, _) => CustomPaint(
        painter: _SoundWave(
          phase: _animation.value,
          level: _level,
          active: active,
          reverse: reverse,
        ),
      ),
    ),
  );

  Widget _microphone(bool listening) => Container(
    width: 112,
    height: 112,
    padding: const EdgeInsets.all(5),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFB6A2FF), Color(0xFF7A5BFF)],
      ),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF8B69FF).withValues(alpha: .28),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFC3B3FF), width: 1.5),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF9D7EFF), Color(0xFF7450FA)],
        ),
      ),
      child: IconButton(
        key: const ValueKey('pronunciation-microphone'),
        tooltip: listening
            ? t('Dinlemeyi durdur', 'Stop listening')
            : t('Konuşmaya başla', 'Start speaking'),
        onPressed: _starting || _stopping
            ? null
            : listening
            ? _stop
            : _start,
        icon: _starting || _stopping
            ? const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Icon(
                listening ? Icons.stop_rounded : Icons.mic_none_rounded,
                size: 49,
                color: Colors.white,
              ),
      ),
    ),
  );
}

class _Sparkle extends StatelessWidget {
  const _Sparkle({required this.size});
  final double size;
  @override
  Widget build(BuildContext context) => Icon(
    Icons.auto_awesome_rounded,
    size: size,
    color: const Color(0xFFDDD2FF),
  );
}

class _SoundWave extends CustomPainter {
  const _SoundWave({
    required this.phase,
    required this.level,
    required this.active,
    required this.reverse,
  });
  final double phase, level;
  final bool active, reverse;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 11; i++) {
      final position = i / 10;
      final envelope = math.sin(position * math.pi);
      final movement =
          .35 + .65 * math.sin(i * 1.7 + phase * math.pi * 4).abs();
      final height = active
          ? 5 + (14 + level * 32) * envelope * movement
          : 4 + 31 * envelope * (.4 + .6 * math.sin(i * 1.9).abs());
      paint.color = const Color(
        0xFFAA91FF,
      ).withValues(alpha: .5 + .4 * envelope);
      final x = (reverse ? 1 - position : position) * (size.width - 4) + 2;
      canvas.drawLine(
        Offset(x, (size.height - height) / 2),
        Offset(x, (size.height + height) / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SoundWave old) =>
      phase != old.phase ||
      level != old.level ||
      active != old.active ||
      reverse != old.reverse;
}
