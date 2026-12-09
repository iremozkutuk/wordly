import 'package:flutter/material.dart';
import 'package:wordly/app/theme/text_styles.dart';
import 'chat_suggestion_card.dart';
import 'robot_avatar.dart';
import 'chat_palette.dart';

class ChatWelcome extends StatelessWidget {
  const ChatWelcome({
    super.key,
    required this.turkish,
    required this.enabled,
    required this.onAskWord,
    required this.onPracticePronunciation,
    required this.onOpenGames,
    required this.onSend,
  });

  final bool turkish, enabled;
  final VoidCallback onAskWord, onPracticePronunciation, onOpenGames;
  final ValueChanged<String> onSend;

  String t(String tr, String en) => turkish ? tr : en;

  @override
  Widget build(BuildContext context) {
    final dark = ChatPalette.dark(context);
    final ink = ChatPalette.ink(context);
    final card = ChatPalette.card(context);
    final suggestions = [
      (
        t('Bir kelimenin anlamını sor', 'Ask about a word'),
        Icons.menu_book_rounded,
        const Color(0xFF6385F7),
        onAskWord,
      ),
      (
        t('Örnek cümle iste', 'Ask for an example'),
        Icons.forum_rounded,
        const Color(0xFFA16EE7),
        () => onSend(
          'Help me write example sentences. Ask me which English word I want to practice.',
        ),
      ),
      (
        t('Telaffuz çalışalım', 'Practice pronunciation'),
        Icons.volume_up_rounded,
        const Color(0xFF8758EA),
        onPracticePronunciation,
      ),
      (
        t('Günlük konuşma pratiği yap', 'Practice daily conversation'),
        Icons.smart_toy_rounded,
        const Color(0xFF6B81EB),
        () => onSend(
          'Let us practice an everyday conversation in English. Start with a simple question.',
        ),
      ),
      (
        t('Kendi cümleni kontrol et', 'Check your sentence'),
        Icons.spellcheck_rounded,
        const Color(0xFFE880A6),
        () => onSend(
          'Help me check an English sentence. Ask me to write my sentence, then explain any correction briefly.',
        ),
      ),
      (
        t('Kelimelerle ilgili oyunlar', 'Play vocabulary games'),
        Icons.sports_esports_rounded,
        const Color(0xFFE9AE48),
        onOpenGames,
      ),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 13, 18, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final size = constraints.maxWidth < 330 ? 82.0 : 104.0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 21),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFFB7A6ED,
                            ).withValues(alpha: .20),
                            blurRadius: 24,
                          ),
                        ],
                      ),
                      child: RobotAvatar(
                        pose: RobotPose.portrait,
                        width: size,
                        height: size,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            left: 7,
                            bottom: -10,
                            child: CustomPaint(
                              size: const Size(23, 17),
                              painter: _BubbleTail(card),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.fromLTRB(18, 17, 16, 18),
                            decoration: BoxDecoration(
                              color: card,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: Colors.white.withValues(
                                  alpha: dark ? .05 : .8,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(text: t('Merhaba! ', 'Hello! ')),
                                      const WidgetSpan(
                                        alignment: PlaceholderAlignment.middle,
                                        child: Icon(
                                          Icons.waving_hand_rounded,
                                          color: Color(0xFFFFBD58),
                                          size: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                  style: TextStyle(
                                    color: ink,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    fontFamily:
                                        AppTextStyles.pageTitle.fontFamily,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  t(
                                    'İngilizce öğrenme yolculuğunda sana nasıl yardımcı olabilirim?',
                                    'How can I help you on your English learning journey?',
                                  ),
                                  style: TextStyle(
                                    color: ink,
                                    fontSize: 15,
                                    height: 1.55,
                                    fontWeight: FontWeight.w500,
                                    fontFamily:
                                        AppTextStyles.pageTitle.fontFamily,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(left: 38),
            child: Column(
              children: [
                for (final (label, icon, color, action) in suggestions)
                  ChatSuggestionCard(
                    label: label,
                    icon: icon,
                    color: color,
                    onTap: enabled ? action : null,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BubbleTail extends CustomPainter {
  const _BubbleTail(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..quadraticBezierTo(size.width * .45, size.height * .9, 0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _BubbleTail oldDelegate) =>
      color != oldDelegate.color;
}
