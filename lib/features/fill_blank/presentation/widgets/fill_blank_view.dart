import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../domain/entities/fill_blank_question.dart';

/// Intro layout only; catalog loading and navigation belong to FillBlankPage.
class FillBlankView extends StatelessWidget {
  const FillBlankView({
    super.key,
    required this.questions,
    required this.onStart,
    this.turkish = true,
  });
  final List<FillBlankQuestion> questions;
  final VoidCallback onStart;
  final bool turkish;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF21194D);
    const muted = Color(0xFF8E83C5);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: LayoutBuilder(
          builder: (context, viewport) {
            final heroHeight = (viewport.maxHeight * .43).clamp(190.0, 340.0);
            return SingleChildScrollView(
              key: const ValueKey('fill-blank-content'),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: math.max(0, viewport.maxHeight - 24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 11,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              color: const Color(0xFFECE8FF),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: .1,
                              heightFactor: 1,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFB09AFF),
                                      Color(0xFF7D48FF),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Text(
                          '1/10',
                          style: TextStyle(
                            color: Color(0xFF8175C5),
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: heroHeight,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: heroHeight * .92,
                            height: heroHeight * .92,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  Color(0xFFE3D9FF),
                                  Color(0xFFF0EBFF),
                                  Color(0xFFF8F6FF),
                                ],
                              ),
                            ),
                          ),
                          Image.asset(
                            'assets/images/fill_blank_robot.png',
                            width: double.infinity,
                            height: heroHeight,
                            fit: BoxFit.contain,
                            excludeFromSemantics: true,
                          ),
                          Positioned(
                            top: heroHeight * .18,
                            right: 4,
                            child: const Icon(
                              Icons.auto_awesome_rounded,
                              color: Color(0xFFDFD0FF),
                              size: 28,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Container(
                      constraints: BoxConstraints(
                        minHeight: math.max(
                          280,
                          viewport.maxHeight - heroHeight - 78,
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 28, 20, 18),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .95),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFFB4A3ED,
                            ).withValues(alpha: .06),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            children: [
                              Text(
                                turkish
                                    ? 'Cümledeki boşluğu\ndoğru kelimeyle tamamla.'
                                    : 'Complete the sentence\nwith the right word.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: ink,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800,
                                  height: 1.35,
                                  letterSpacing: -.5,
                                ),
                              ),
                              const SizedBox(height: 24),
                              Text(
                                questions.isEmpty
                                    ? (turkish
                                          ? 'Bu seviyede henüz uygun cümle yok.'
                                          : 'No sentences available for this level yet.')
                                    : (turkish
                                          ? 'Cümleyi dikkatlice oku ve\nen uygun kelimeyi seç.'
                                          : 'Read the sentence carefully\nand choose the best word.'),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: muted,
                                  fontSize: 17,
                                  height: 1.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 56),
                            child: SizedBox(
                              width: double.infinity,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(30),
                                  gradient: LinearGradient(
                                    colors: questions.isEmpty
                                        ? const [
                                            Color(0xFFD5CCF4),
                                            Color(0xFFD5CCF4),
                                          ]
                                        : const [
                                            Color(0xFF8B4BFF),
                                            Color(0xFF683DFF),
                                          ],
                                  ),
                                ),
                                child: FilledButton(
                                  key: const ValueKey('start-fill-blank'),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    disabledBackgroundColor: Colors.transparent,
                                    foregroundColor: Colors.white,
                                    disabledForegroundColor: Colors.white,
                                    minimumSize: const Size.fromHeight(58),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 16,
                                    ),
                                    textStyle: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    shape: const StadiumBorder(),
                                  ),
                                  onPressed: questions.isEmpty ? null : onStart,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          turkish ? 'Başla' : 'Start',
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      const Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 23,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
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
    );
  }
}
