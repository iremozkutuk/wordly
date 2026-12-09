import 'package:flutter/material.dart';
import 'package:wordly/app/theme/text_styles.dart';
import 'chat_palette.dart';

class ChatComposer extends StatelessWidget {
  const ChatComposer({
    super.key,
    required this.input,
    required this.turkish,
    required this.enabled,
    required this.sending,
    required this.listening,
    required this.voiceStarting,
    required this.onNewChat,
    required this.onSend,
    required this.onToggleVoice,
  });

  final TextEditingController input;
  final bool turkish, enabled, sending, listening, voiceStarting;
  final VoidCallback? onNewChat;
  final VoidCallback onSend, onToggleVoice;

  String t(String tr, String en) => turkish ? tr : en;

  @override
  Widget build(BuildContext context) {
    final dark = ChatPalette.dark(context);
    final ink = ChatPalette.ink(context);
    final muted = ChatPalette.muted(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: dark
            ? const Color(0xFF241E33)
            : Colors.white.withValues(alpha: .72),
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: dark ? .04 : .75),
          ),
        ),
      ),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: input,
        builder: (context, value, child) {
          final hasText = value.text.trim().isNotEmpty;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: dark ? const Color(0xFF322A44) : Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: dark
                          ? const Color(0xFF443A59)
                          : const Color(0xFFEDE8F4),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF8B78AC).withValues(alpha: .035),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(4),
                        child: IconButton(
                          tooltip: t('Yeni sohbet', 'New chat'),
                          onPressed: voiceStarting ? null : onNewChat,
                          icon: Icon(Icons.add_rounded, color: ink, size: 25),
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: input,
                          enabled: enabled && !voiceStarting,
                          minLines: 1,
                          maxLines: 3,
                          maxLength: 2000,
                          style: TextStyle(
                            color: ink,
                            fontSize: 15,
                            height: 1.4,
                            fontFamily: AppTextStyles.pageTitle.fontFamily,
                          ),
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            hintText: listening
                                ? t('Dinliyorum…', 'Listening…')
                                : t('Bir şey sor…', 'Ask me anything…'),
                            hintStyle: TextStyle(
                              color: muted,
                              fontSize: 14,
                              fontFamily: AppTextStyles.pageTitle.fontFamily,
                            ),
                            hintMaxLines: 1,
                            counterText: '',
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.fromLTRB(
                              0,
                              17,
                              12,
                              17,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Container(
                width: 53,
                height: 53,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: listening
                        ? [const Color(0xFFF28BAE), const Color(0xFFCF5D97)]
                        : [const Color(0xFF8872FF), const Color(0xFF6250E8)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF7360E7).withValues(alpha: .22),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: IconButton(
                  tooltip: listening
                      ? t('Dinlemeyi bitir', 'Stop listening')
                      : hasText
                      ? t('Gönder', 'Send')
                      : t('Sesle yaz', 'Voice typing'),
                  onPressed: !enabled || voiceStarting
                      ? null
                      : listening || !hasText
                      ? onToggleVoice
                      : onSend,
                  icon: voiceStarting || sending
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(
                          listening
                              ? Icons.stop_rounded
                              : hasText
                              ? Icons.arrow_upward_rounded
                              : Icons.mic_none_rounded,
                          color: Colors.white,
                          size: 27,
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
