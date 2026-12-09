import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../words/domain/word.dart';
import '../domain/word_hunt_round.dart';
import 'word_hunt_game.dart';
import 'word_hunt_surface.dart';

class WordHuntPage extends StatelessWidget {
  const WordHuntPage({
    super.key,
    required this.words,
    required this.learnerLevel,
    required this.turkish,
  });
  final List<Word> words;
  final String learnerLevel;
  final bool turkish;

  @override
  Widget build(BuildContext context) {
    final available = words.any(
      (w) =>
          WordHuntRound.canBuild(w.english, w.english) &&
          RegExp(r'^[a-zA-Z]{3,7}$').hasMatch(w.english),
    );
    return WordHuntSurface(
      pageKey: const ValueKey('word-hunt-page'),
      turkish: turkish,
      body: LayoutBuilder(
        builder: (context, viewport) {
          final heroHeight = (viewport.maxHeight * .44).clamp(200.0, 350.0);
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: math.max(0, viewport.maxHeight - 26),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    height: heroHeight,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: heroHeight * .9,
                          height: heroHeight * .9,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                Color(0xFFE5DBFF),
                                Color(0xFFF1EBFF),
                                huntBackground,
                              ],
                            ),
                          ),
                        ),
                        Image.asset(
                          'assets/images/word_hunt_robot.png',
                          width: double.infinity,
                          height: heroHeight,
                          fit: BoxFit.contain,
                          excludeFromSemantics: true,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 24,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Column(
                      children: [
                        Text(
                          turkish
                              ? 'Harflerden anlamlı\nİngilizce kelimeler bul.'
                              : 'Find English words\nfrom the letters.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: huntInk,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            height: 1.35,
                            letterSpacing: -.5,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          available
                              ? turkish
                                    ? 'Verilen harflerle en fazla kelimeyi\nbularak puan topla!'
                                    : 'Find as many words as you can\nand earn points!'
                              : turkish
                              ? 'Bu oyun için uygun kelime bulunamadı.'
                              : 'No suitable words available.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: huntMuted,
                            fontSize: 16,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 28),
                        Row(
                          children: [
                            Expanded(
                              child: LinearProgressIndicator(
                                value: .1,
                                minHeight: 11,
                                color: const Color(0xFF976CFF),
                                backgroundColor: const Color(0xFFECE8FF),
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            const SizedBox(width: 16),
                            const Text(
                              '1/10',
                              style: TextStyle(
                                color: huntMuted,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: HuntButton(
                      key: const ValueKey('start-word-hunt'),
                      label: turkish ? 'Başla' : 'Start',
                      onPressed: !available
                          ? null
                          : () => Navigator.of(context).push<void>(
                              MaterialPageRoute(
                                builder: (_) => WordHuntGame(
                                  words: words,
                                  learnerLevel: learnerLevel,
                                  turkish: turkish,
                                ),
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
    );
  }
}
