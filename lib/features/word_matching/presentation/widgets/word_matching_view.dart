import 'package:flutter/material.dart';
import 'package:wordly/app/theme/text_styles.dart';
import '../../domain/entities/word_match_pair.dart';
import '../../domain/entities/word_matching_session.dart';
import '../pages/word_matching_game.dart';

/// Data loading stays in WordMatchingPage.
class WordMatchingView extends StatelessWidget {
  const WordMatchingView({super.key, required this.pairs, this.turkish = true});

  final List<WordMatchPair> pairs;
  final bool turkish;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Image.asset('assets/images/bulmaca.png', width: 240),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: const LinearProgressIndicator(
                    value: 0,
                    minHeight: 9,
                    backgroundColor: Color(0xFFE8E7FA),
                    color: Color(0xFF8050FF),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '0/${pairs.length.clamp(0, WordMatchingSession.roundSize)}',
                style: TextStyle(
                  color: Color(0xFF7775AF),
                  fontFamily: AppTextStyles.pageTitle.fontFamily,
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFE8E7FA),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Text(
                  turkish
                      ? 'Kelimeleri doğru anlamlarıyla eşleştir'
                      : 'Match the words with their meanings',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    fontFamily: AppTextStyles.pageTitle.fontFamily,
                  ),
                ),
                const SizedBox(height: 40),
                Text(
                  turkish
                      ? 'Tüm eşleşmeleri doğru yaptığında bir sonraki seviyeye geçersin.'
                      : 'Match every word correctly to move to the next round.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: AppTextStyles.pageTitle.fontFamily,
                  ),
                ),
                const SizedBox(height: 70),
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: FilledButton(
                    key: const ValueKey('start-word-matching'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF714AFC),
                      foregroundColor: Colors.white,
                      textStyle: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: pairs.isEmpty
                        ? null
                        : () => Navigator.of(context).push<void>(
                            MaterialPageRoute(
                              builder: (_) => WordMatchingGame(
                                pairs: pairs,
                                turkish: turkish,
                              ),
                            ),
                          ),
                    child: Text(turkish ? 'Başla' : 'Start'),
                  ),
                ),
                if (pairs.isEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    turkish
                        ? 'Bu seviyede eşleştirilecek kelime yok.'
                        : 'No words available for this level.',
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
