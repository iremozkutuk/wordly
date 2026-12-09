import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:wordly/app/theme/text_styles.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../learning/presentation/learning_controller.dart';
import '../chat_controller.dart';
import 'chat_notices.dart';
import 'chat_palette.dart';

class ChatHistorySheet extends ConsumerWidget {
  const ChatHistorySheet({super.key, required this.onOpenConversation});

  final ValueChanged<String> onOpenConversation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(chatProvider);
    final language =
        ref.watch(
          learningProvider.select(
            (learning) => learning.asData?.value.language,
          ),
        ) ??
        'tr';
    final muted = ChatPalette.muted(context);
    final ink = ChatPalette.ink(context);
    String t(String tr, String en) => language == 'tr' ? tr : en;
    return SafeArea(
      top: false,
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 8, 12),
              child: Row(
                children: [
                  Icon(Icons.history_rounded, color: muted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      t('Geçmiş sohbetler', 'Chat history'),
                      style: TextStyle(
                        color: ink,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        fontFamily: AppTextStyles.pageTitle.fontFamily,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: t('Geçmişi kapat', 'Close history'),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Expanded(child: _buildHistory(context, ref, state, language)),
          ],
        ),
      ),
    );
  }

  Widget _buildHistory(
    BuildContext context,
    WidgetRef ref,
    ChatState state,
    String language,
  ) {
    final turkish = language == 'tr';
    String t(String tr, String en) => turkish ? tr : en;
    if (state.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.storageError == 'load') {
      return Center(
        child: ChatStorageNotice(
          loadFailed: true,
          turkish: turkish,
          onRetry: state.sending
              ? null
              : () => ref.read(chatProvider.notifier).reload(),
        ),
      );
    }
    if (state.history.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            t('Henüz kayıtlı sohbetin yok.', 'No saved chats yet.'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ChatPalette.muted(context),
              fontFamily: AppTextStyles.pageTitle.fontFamily,
            ),
          ),
        ),
      );
    }

    final history = [...state.history]
      ..sort((a, b) {
        final order = b.updatedAt.compareTo(a.updatedAt);
        return order == 0 ? b.id.compareTo(a.id) : order;
      });
    final dateFormat = DateFormat('dd MMM · HH:mm', language);
    final disabled = state.sending || state.storageError != null;
    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: history.length,
      itemBuilder: (_, index) {
        final conversation = history[index];
        return ListTile(
          key: ValueKey('conversation-${conversation.id}'),
          selected: state.activeId == conversation.id,
          selectedTileColor: AppColors.purple.withValues(alpha: .08),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          leading: const Icon(
            Icons.chat_bubble_outline_rounded,
            color: AppColors.purple,
          ),
          title: Text(
            conversation.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '${dateFormat.format(conversation.updatedAt)} · '
            '${conversation.messages.length} ${t('mesaj', 'messages')}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: disabled
              ? null
              : () {
                  Navigator.pop(context);
                  onOpenConversation(conversation.id);
                },
          trailing: IconButton(
            tooltip: t('Sohbeti sil', 'Delete chat'),
            onPressed: disabled
                ? null
                : () => _confirmDelete(context, ref, conversation.id, turkish),
            icon: const Icon(Icons.delete_outline_rounded, size: 21),
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String id,
    bool turkish,
  ) async {
    String t(String tr, String en) => turkish ? tr : en;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t('Sohbet silinsin mi?', 'Delete this chat?')),
        content: Text(
          t(
            'Bu konuşmanın mesajları cihazından silinecek.',
            'This conversation’s messages will be removed from your device.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t('Vazgeç', 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t('Sil', 'Delete')),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      try {
        await ref.read(chatProvider.notifier).delete(id);
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                t(
                  'Sohbet silinemedi. Tekrar dene.',
                  'Could not delete this chat. Please retry.',
                ),
              ),
            ),
          );
        }
      }
    }
  }
}
