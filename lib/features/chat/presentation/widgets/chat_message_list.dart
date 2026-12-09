import 'package:flutter/material.dart';
import 'package:wordly/app/theme/text_styles.dart';
import '../../domain/chat_message.dart';
import 'robot_avatar.dart';
import 'word_definition_card.dart';
import 'chat_palette.dart';

class ChatMessageList extends StatelessWidget {
  const ChatMessageList({
    super.key,
    required this.messages,
    required this.scrollController,
    required this.turkish,
    required this.sending,
    required this.reactionsEnabled,
    required this.onSpeak,
    required this.onFeedback,
    required this.onBookmark,
  });

  final List<ChatMessage> messages;
  final ScrollController scrollController;
  final bool turkish, sending, reactionsEnabled;
  final ValueChanged<String> onSpeak;
  final void Function(int, String) onFeedback;
  final ValueChanged<int> onBookmark;

  String t(String tr, String en) => turkish ? tr : en;

  @override
  Widget build(BuildContext context) {
    final dark = ChatPalette.dark(context);
    final ink = ChatPalette.ink(context);
    final muted = ChatPalette.muted(context);
    final card = ChatPalette.card(context);
    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
      itemCount: messages.length + (sending ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == messages.length) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const RobotAvatar(pose: RobotPose.thinking),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: card,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 13,
                          height: 13,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            t('Wordly düşünüyor…', 'Wordly is thinking…'),
                            style: TextStyle(
                              color: muted,
                              fontSize: 14,
                              fontFamily: AppTextStyles.pageTitle.fontFamily,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        final message = messages[index];
        final user = message.role == 'user';
        if (!user && message.definition != null) {
          return WordDefinitionCard(
            message: message,
            turkish: turkish,
            enabled: reactionsEnabled,
            onSpeak: () => onSpeak(message.definition!.word),
            onFeedback: (feedback) => onFeedback(index, feedback),
            onBookmark: () => onBookmark(index),
          );
        }
        final bubble = Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * .82,
          ),
          padding: const EdgeInsets.fromLTRB(17, 14, 17, 13),
          decoration: BoxDecoration(
            gradient: user
                ? const LinearGradient(
                    colors: [Color(0xFF7961F0), Color(0xFF6255DF)],
                  )
                : null,
            color: user ? null : card,
            border: user
                ? null
                : Border.all(
                    color: Colors.white.withValues(alpha: dark ? .06 : .85),
                  ),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(23),
              topRight: const Radius.circular(23),
              bottomLeft: Radius.circular(user ? 23 : 5),
              bottomRight: Radius.circular(user ? 5 : 23),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF73608E).withValues(alpha: .04),
                blurRadius: 18,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              SelectableText(
                message.content,
                style: TextStyle(
                  color: user ? Colors.white : ink,
                  fontSize: 15,
                  height: 1.55,
                  fontFamily: AppTextStyles.pageTitle.fontFamily,
                ),
              ),
              if (!user)
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: InkWell(
                    onTap: () => onSpeak(message.content),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 5,
                        horizontal: 2,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.volume_up_rounded, size: 16, color: muted),
                          const SizedBox(width: 5),
                          Text(
                            t('Dinle', 'Listen'),
                            style: TextStyle(
                              color: muted,
                              fontSize: 11,
                              fontFamily: AppTextStyles.pageTitle.fontFamily,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: user
              ? Align(alignment: Alignment.centerRight, child: bubble)
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const RobotAvatar(
                      pose: RobotPose.portrait,
                      width: 44,
                      height: 44,
                    ),
                    const SizedBox(width: 9),
                    Flexible(child: bubble),
                  ],
                ),
        );
      },
    );
  }
}
