import 'package:flutter/material.dart';
import '../../domain/chat_message.dart';
import 'robot_avatar.dart';

class WordDefinitionCard extends StatelessWidget {
  const WordDefinitionCard({
    super.key,
    required this.message,
    required this.onSpeak,
    required this.onFeedback,
    required this.onBookmark,
    required this.enabled,
    required this.turkish,
  });
  final ChatMessage message;
  final VoidCallback onSpeak, onBookmark;
  final ValueChanged<String> onFeedback;
  final bool enabled, turkish;

  @override
  Widget build(BuildContext context) {
    final definition = message.definition!;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xFFF4EFFC) : const Color(0xFF17152E);
    final muted = dark ? const Color(0xFFB7AFCB) : const Color(0xFF89839F);
    final card = dark
        ? const Color(0xFF302B43)
        : Colors.white.withValues(alpha: .88);
    const purple = Color(0xFF6D59E8);
    Widget action(
      IconData icon,
      String label,
      bool selected,
      VoidCallback callback,
    ) => IconButton(
      tooltip: label,
      isSelected: selected,
      style: IconButton.styleFrom(
        backgroundColor: selected ? purple.withValues(alpha: .12) : card,
        foregroundColor: selected ? purple : muted,
      ),
      onPressed: enabled ? callback : null,
      icon: Icon(icon, size: 21),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 18),
            child: RobotAvatar(pose: RobotPose.portrait, width: 48, height: 48),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 18, 18, 20),
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: DefaultTextStyle.merge(
                    style: TextStyle(color: ink, fontSize: 16, height: 1.45),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              turkish ? 'Tabii!' : 'Of course!',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 5),
                            const Icon(
                              Icons.emoji_emotions_rounded,
                              color: Color(0xFFF4BD4F),
                              size: 20,
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 5,
                          children: [
                            Text(
                              definition.word,
                              style: const TextStyle(
                                fontSize: 25,
                                height: 1.2,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            IconButton(
                              tooltip: turkish
                                  ? 'Kelimeyi dinle'
                                  : 'Listen to the word',
                              onPressed: onSpeak,
                              style: IconButton.styleFrom(
                                backgroundColor: purple.withValues(alpha: .08),
                                foregroundColor: purple,
                                minimumSize: const Size(40, 40),
                              ),
                              icon: const Icon(
                                Icons.volume_up_rounded,
                                size: 23,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          definition.pronunciation,
                          style: TextStyle(color: muted, fontSize: 16),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDE4EE),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            definition.partOfSpeech,
                            style: const TextStyle(
                              color: Color(0xFFD94B83),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          definition.meaning,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        for (final example in definition.examples)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '•',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text.rich(
                                        TextSpan(
                                          children: _highlight(
                                            example.english,
                                            definition.word,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        example.turkish,
                                        style: TextStyle(
                                          color: muted,
                                          fontSize: 14,
                                          height: 1.4,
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
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 4,
                  children: [
                    action(
                      message.feedback == 'like'
                          ? Icons.thumb_up_alt
                          : Icons.thumb_up_alt_outlined,
                      turkish ? 'Faydalı' : 'Helpful',
                      message.feedback == 'like',
                      () => onFeedback('like'),
                    ),
                    action(
                      message.feedback == 'dislike'
                          ? Icons.thumb_down_alt
                          : Icons.thumb_down_alt_outlined,
                      turkish ? 'Faydalı değil' : 'Not helpful',
                      message.feedback == 'dislike',
                      () => onFeedback('dislike'),
                    ),
                    action(
                      message.bookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      message.bookmarked
                          ? (turkish ? 'Kaydı kaldır' : 'Remove bookmark')
                          : (turkish ? 'Cevabı kaydet' : 'Bookmark answer'),
                      message.bookmarked,
                      onBookmark,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<InlineSpan> _highlight(String text, String word) {
    final matches = RegExp(
      '\\b${RegExp.escape(word)}\\b',
      caseSensitive: false,
    ).allMatches(text);
    final spans = <InlineSpan>[];
    var start = 0;
    for (final match in matches) {
      spans.add(TextSpan(text: text.substring(start, match.start)));
      spans.add(
        TextSpan(
          text: text.substring(match.start, match.end),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      );
      start = match.end;
    }
    spans.add(TextSpan(text: text.substring(start)));
    return spans;
  }
}
