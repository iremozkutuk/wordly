import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';

class WordQueryDialog extends StatefulWidget {
  const WordQueryDialog({super.key, required this.turkish});
  final bool turkish;
  @override
  State<WordQueryDialog> createState() => _WordQueryDialogState();
}

class _WordQueryDialogState extends State<WordQueryDialog> {
  final _input = TextEditingController();
  final _form = GlobalKey<FormState>();
  final _random = math.Random();
  static const _examples = [
    'opportunity',
    'explore',
    'adventure',
    'confident',
    'success',
  ];
  String t(String tr, String en) => widget.turkish ? tr : en;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _choose(String word) {
    _form.currentState?.reset();
    _input.value = TextEditingValue(
      text: word,
      selection: TextSelection.collapsed(offset: word.length),
    );
  }

  void _shuffle() {
    final choices = _examples
        .where((word) => word != _input.text.trim())
        .toList();
    _choose(choices[_random.nextInt(choices.length)]);
  }

  void _submit() {
    if (_form.currentState!.validate()) {
      Navigator.of(context).pop(_input.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
      child: Dialog(
        key: const ValueKey('word-query-dialog'),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        backgroundColor: Colors.transparent,
        elevation: 0,
        constraints: const BoxConstraints(maxWidth: 820),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: const Color(0xFFAF9BFF).withValues(alpha: .65),
                width: 1.5,
              ),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF1C254F),
                  Color(0xFF35307E),
                  Color(0xFF201B4B),
                ],
              ),
            ),
            child: SingleChildScrollView(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 560;
                  final padding = wide ? 36.0 : 22.0;
                  final stackedActions =
                      constraints.maxWidth < 340 ||
                      MediaQuery.textScalerOf(context).scale(14) > 20;
                  return Stack(
                    children: [
                      const Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(painter: _QueryWaves()),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(padding),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(
                                          text: 'Wordly ',
                                          style: TextStyle(color: Colors.white),
                                        ),
                                        TextSpan(
                                          text: 'AI',
                                          style: TextStyle(
                                            color: Color(0xFFA778FF),
                                          ),
                                        ),
                                        WidgetSpan(
                                          alignment:
                                              PlaceholderAlignment.middle,
                                          child: Padding(
                                            padding: EdgeInsets.only(left: 9),
                                            child: Icon(
                                              Icons.auto_awesome_rounded,
                                              color: Color(0xFFB388FF),
                                              size: 24,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    style: TextStyle(
                                      fontSize: 21,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  key: const ValueKey('close-word-query'),
                                  tooltip: t('Kapat', 'Close'),
                                  style: IconButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    backgroundColor: Colors.white.withValues(
                                      alpha: .12,
                                    ),
                                    side: BorderSide(
                                      color: Colors.white.withValues(
                                        alpha: .18,
                                      ),
                                    ),
                                  ),
                                  onPressed: () => Navigator.of(context).pop(),
                                  icon: const Icon(Icons.close_rounded),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            _intro(wide),
                            const SizedBox(height: 22),
                            _wordInput(),
                            const SizedBox(height: 14),
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 12,
                              children: [
                                Text(
                                  t('Örnek kelimeler', 'Try a word'),
                                  style: const TextStyle(
                                    color: Color(0xFFE0D9FF),
                                    fontSize: 14,
                                  ),
                                ),
                                TextButton.icon(
                                  key: const ValueKey('random-query-word'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: const Color(0xFFE3D8FF),
                                  ),
                                  onPressed: _shuffle,
                                  icon: const Icon(
                                    Icons.shuffle_rounded,
                                    color: Color(0xFFBE97FF),
                                    size: 21,
                                  ),
                                  label: Text(
                                    t('Rastgele kelime', 'Random word'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  for (final word in _examples)
                                    Padding(
                                      padding: const EdgeInsets.only(right: 10),
                                      child: ActionChip(
                                        key: ValueKey('query-example-$word'),
                                        label: Text(word),
                                        onPressed: () => _choose(word),
                                        labelStyle: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                        ),
                                        color: const WidgetStatePropertyAll(
                                          Color(0xFF7563AF),
                                        ),
                                        side: BorderSide(
                                          color: const Color(
                                            0xFFCEBBFF,
                                          ).withValues(alpha: .25),
                                        ),
                                        shape: const StadiumBorder(),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 8,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            if (stackedActions)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _submitButton(),
                                  const SizedBox(height: 10),
                                  _cancelButton(),
                                ],
                              )
                            else
                              Row(
                                children: [
                                  Expanded(flex: 4, child: _cancelButton()),
                                  const SizedBox(width: 12),
                                  Expanded(flex: 6, child: _submitButton()),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _intro(bool wide) {
    final titleStyle = TextStyle(
      color: Colors.white,
      fontSize: wide ? 37 : 27,
      fontWeight: FontWeight.w800,
      height: 1.15,
      letterSpacing: -.8,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: wide ? 6 : 7,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t('Hangi kelimeyi', 'Which word'), style: titleStyle),
                  ShaderMask(
                    blendMode: BlendMode.srcIn,
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [Color(0xFFA6A3FF), Color(0xFFA16AFF)],
                    ).createShader(bounds),
                    child: Text(
                      t('öğrenmek istersin?', 'would you like to learn?'),
                      style: titleStyle,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              flex: 4,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    height: wide ? 225 : 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFF9768FF).withValues(alpha: .65),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  Transform.scale(
                    scale: 1.3,
                    child: Image.asset(
                      'assets/images/word_query_robot.png',
                      height: wide ? 240 : 155,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    ),
                  ),
                  const Positioned(
                    top: 7,
                    left: 0,
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      color: Color(0xFFE0C8FF),
                      size: 18,
                    ),
                  ),
                  const Positioned(
                    right: 0,
                    bottom: 24,
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      color: Color(0xFF82D8FF),
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          t(
            'İngilizce bir kelime yaz; anlamını, örnek cümlelerini ve daha fazlasını birlikte keşfedelim!',
            'Enter an English word. Let’s explore its meaning, example sentences and more!',
          ),
          style: TextStyle(
            color: const Color(0xFFC9C4EF),
            fontSize: wide ? 18 : 15,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _wordInput() => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(32),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF9780FF).withValues(alpha: .65),
          blurRadius: 22,
          spreadRadius: 2,
        ),
        BoxShadow(
          color: const Color(0xFF8EDCFF).withValues(alpha: .22),
          blurRadius: 9,
          spreadRadius: 1,
        ),
      ],
    ),
    child: Form(
      key: _form,
      child: ValueListenableBuilder(
        valueListenable: _input,
        builder: (context, value, _) => TextFormField(
          key: const ValueKey('word-query-input'),
          controller: _input,
          maxLength: 80,
          textInputAction: TextInputAction.send,
          autocorrect: false,
          style: const TextStyle(color: Color(0xFF3A2E6A), fontSize: 16),
          cursorColor: const Color(0xFF8052FF),
          decoration: InputDecoration(
            hintText: t('İngilizce kelimeyi yaz...', 'Type an English word...'),
            hintStyle: const TextStyle(color: Color(0xFF9C90C8), fontSize: 15),
            counterText: '',
            filled: true,
            fillColor: const Color(0xFFF4F0FF),
            prefixIcon: const Padding(
              padding: EdgeInsets.only(left: 8, right: 4),
              child: Icon(
                Icons.search_rounded,
                color: Color(0xFF8052FF),
                size: 27,
              ),
            ),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    key: const ValueKey('clear-query-word'),
                    tooltip: t('Kelimeyi temizle', 'Clear word'),
                    onPressed: () => _choose(''),
                    icon: const Icon(
                      Icons.cancel_rounded,
                      color: Color(0xFFA598D2),
                      size: 22,
                    ),
                  ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 20,
              horizontal: 16,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(32),
              borderSide: const BorderSide(color: Color(0xFFCCBEFF), width: 2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(32),
              borderSide: const BorderSide(color: Colors.white, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(32),
              borderSide: const BorderSide(color: Color(0xFFFFB4CB), width: 2),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(32),
              borderSide: const BorderSide(color: Color(0xFFFFB4CB), width: 2),
            ),
            errorStyle: const TextStyle(color: Color(0xFFFFD0DF)),
            errorMaxLines: 3,
          ),
          validator: (value) =>
              RegExp(
                r"^[A-Za-z]+(?:[ '-][A-Za-z]+)*$",
              ).hasMatch(value?.trim() ?? '')
              ? null
              : t(
                  'Bir İngilizce kelime veya kısa ifade yaz.',
                  'Enter an English word or short phrase.',
                ),
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
    ),
  );

  Widget _cancelButton() => OutlinedButton.icon(
    onPressed: () => Navigator.of(context).pop(),
    style: OutlinedButton.styleFrom(
      foregroundColor: Colors.white,
      backgroundColor: Colors.white.withValues(alpha: .13),
      side: BorderSide(color: Colors.white.withValues(alpha: .25)),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      shape: const StadiumBorder(),
    ),
    icon: const Icon(Icons.close_rounded, size: 19),
    label: Text(
      t('Vazgeç', 'Cancel'),
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
    ),
  );

  Widget _submitButton() => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(32),
      gradient: const LinearGradient(
        colors: [Color(0xFF9156FF), Color(0xFF7542FF)],
      ),
      border: Border.all(color: const Color(0xFFBF95FF), width: 1.5),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF955DFF).withValues(alpha: .38),
          blurRadius: 20,
        ),
      ],
    ),
    child: FilledButton(
      onPressed: _submit,
      style: FilledButton.styleFrom(
        backgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
        shape: const StadiumBorder(),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 7,
        children: [
          const Icon(Icons.auto_awesome_rounded, size: 19),
          Text(
            t('Anlamını sor', 'Ask meaning'),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const Icon(Icons.arrow_forward_rounded, size: 19),
        ],
      ),
    ),
  );
}

class _QueryWaves extends CustomPainter {
  const _QueryWaves();
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final glow = Paint()
      ..shader = const RadialGradient(
        center: Alignment(.35, -.15),
        radius: .95,
        colors: [Color(0x997C69FF), Color(0x001C254F)],
      ).createShader(rect);
    canvas.drawRect(rect, glow);
    for (var i = 0; i < 3; i++) {
      final y = size.height * (.47 + i * .12);
      final path = Path()
        ..moveTo(-20, y)
        ..cubicTo(
          size.width * .18,
          y + 145,
          size.width * .69,
          y - 125,
          size.width + 20,
          y - 18,
        )
        ..lineTo(size.width + 20, y + 120)
        ..cubicTo(
          size.width * .6,
          y - 10,
          size.width * .2,
          y + 225,
          -20,
          y + 65,
        )
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF9E6AFF).withValues(alpha: .43 - i * .08),
              const Color(0xFF6C92FF).withValues(alpha: .35 - i * .07),
              const Color(0xFFA782FF).withValues(alpha: .20),
            ],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(_QueryWaves oldDelegate) => false;
}
