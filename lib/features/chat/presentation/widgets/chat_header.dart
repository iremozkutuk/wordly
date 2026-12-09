import 'package:flutter/material.dart';
import 'robot_avatar.dart';
import 'chat_palette.dart';

class ChatHeader extends StatelessWidget {
  const ChatHeader({
    super.key,
    required this.turkish,
    required this.hasMessages,
    required this.ready,
    required this.checking,
    required this.onBack,
    required this.onRefreshConnection,
    required this.onHistory,
    required this.onSettings,
  });

  final bool turkish, hasMessages, ready, checking;
  final VoidCallback? onBack, onSettings;
  final VoidCallback onRefreshConnection, onHistory;

  String t(String tr, String en) => turkish ? tr : en;

  @override
  Widget build(BuildContext context) {
    final dark = ChatPalette.dark(context);
    final ink = ChatPalette.ink(context);
    final muted = ChatPalette.muted(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 9, 12, 12),
      child: Row(
        children: [
          if (hasMessages)
            IconButton(
              tooltip: t('Sohbet başlangıcına dön', 'Back to chat start'),
              onPressed: onBack,
              icon: Icon(Icons.chevron_left_rounded, color: ink, size: 30),
            )
          else
            const SizedBox(width: 12),
          const RobotAvatar(pose: RobotPose.portrait, width: 47, height: 47),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Wordly AI',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.4,
                  ),
                ),
                const SizedBox(height: 3),
                GestureDetector(
                  onTap: onRefreshConnection,
                  child: Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: ready
                              ? const Color(0xFF44C58A)
                              : checking
                              ? const Color(0xFFB8A1F7)
                              : muted,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          checking
                              ? t('Bağlanıyor…', 'Connecting…')
                              : ready
                              ? t('Çevrimiçi', 'Online')
                              : t('Bağlantı yok', 'Offline'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: muted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            key: const ValueKey('open-chat-history'),
            tooltip: t('Geçmiş sohbetler', 'Chat history'),
            onPressed: onHistory,
            icon: Icon(Icons.history_rounded, color: ink),
          ),
          const SizedBox(width: 4),
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: dark ? const Color(0xFF332A47) : const Color(0xFFF1EDF8),
            ),
            child: IconButton(
              tooltip: t('Sohbet ayarları', 'Chat settings'),
              onPressed: onSettings,
              icon: Icon(Icons.more_horiz_rounded, color: ink),
            ),
          ),
        ],
      ),
    );
  }
}
