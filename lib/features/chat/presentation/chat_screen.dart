import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../games/presentation/vocabulary_games_screen.dart';
import '../../home/data/pronunciation_service.dart';
import '../../learning/presentation/learning_controller.dart';
import '../data/voice_input_service.dart';
import 'chat_controller.dart';
import 'widgets/chat_composer.dart';
import 'widgets/chat_header.dart';
import 'widgets/chat_history_sheet.dart';
import 'widgets/chat_message_list.dart';
import 'widgets/chat_notices.dart';
import 'widgets/chat_palette.dart';
import 'widgets/chat_settings_dialog.dart';
import 'widgets/chat_welcome.dart';
import 'widgets/pronunciation_screen.dart';
import 'widgets/word_query_dialog.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});
  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen>
    with WidgetsBindingObserver {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  late final VoiceInputService _voice;
  bool _voiceStarting = false;
  bool _pronunciationOpen = false;

  @override
  void initState() {
    super.initState();
    _voice = ref.read(voiceInputProvider);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!TickerMode.of(context)) _voice.cancel();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    if (lifecycle == AppLifecycleState.resumed) {
      ref.invalidate(chatConnectionProvider);
    }
    if (lifecycle == AppLifecycleState.paused ||
        lifecycle == AppLifecycleState.hidden ||
        lifecycle == AppLifecycleState.detached ||
        (lifecycle == AppLifecycleState.inactive &&
            !_voiceStarting &&
            !_pronunciationOpen)) {
      _voice.cancel();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _voice.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  String t(String tr, String en) =>
      ref.read(learningProvider).asData?.value.text(tr, en) ?? tr;

  void _openGames() {
    _voice.cancel();
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute(builder: (_) => const VocabularyGamesScreen()),
    );
  }

  Future<void> _practicePronunciation() async {
    _voice.cancel();
    FocusManager.instance.primaryFocus?.unfocus();
    _pronunciationOpen = true;
    String? spoken;
    try {
      spoken = await Navigator.of(context, rootNavigator: true).push<String>(
        MaterialPageRoute(
          builder: (_) => PronunciationScreen(
            voice: _voice,
            turkish: t('tr', 'en') == 'tr',
            onSpeak: _speak,
          ),
        ),
      );
    } finally {
      _pronunciationOpen = false;
    }
    if (!mounted || spoken == null) return;
    _send(
      t(
        '"$spoken" ifadesinin telaffuzunu çalışalım. Heceleri ve vurguyu göster, kısa bir tekrar alıştırması ver.',
        'Let’s practice pronouncing "$spoken". Show syllables and word stress, then give a short repeat exercise.',
      ),
    );
  }

  Future<void> _askWord() async {
    _voice.cancel();
    if (!mounted) return;
    final word = await showDialog<String>(
      context: context,
      barrierColor: const Color(0xFF10132E).withValues(alpha: .65),
      builder: (_) => WordQueryDialog(turkish: t('tr', 'en') == 'tr'),
    );
    if (!mounted || word == null) return;
    _input.clear();
    ref
        .read(chatProvider.notifier)
        .send(
          t(
            '"$word" kelimesini açıklar mısın?',
            'Could you explain the word "$word"?',
          ),
          word,
        );
  }

  void _send([String? suggestion]) {
    final text = suggestion ?? _input.text;
    if (text.trim().isEmpty) return;
    _voice.cancel();
    _input.clear();
    ref.read(chatProvider.notifier).send(text);
  }

  Future<void> _showSettings() {
    final settings = ref.read(learningProvider).requireValue.settings;
    final controller = ref.read(learningProvider.notifier);
    return showDialog<void>(
      context: context,
      builder: (_) => ChatSettingsDialog(
        initialAddress: settings['chatAddress'] ?? defaultChatAddress,
        initialCorrections: settings['chatCorrections'] != 'false',
        turkish: t('tr', 'en') == 'tr',
        onSave: (address, corrections) async {
          await controller.setting('chatAddress', address);
          await controller.setting('chatCorrections', '$corrections');
        },
      ),
    );
  }

  Future<void> _showHistory() {
    _voice.cancel();
    FocusManager.instance.primaryFocus?.unfocus();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ChatPalette.card(context),
      showDragHandle: true,
      builder: (_) => ChatHistorySheet(onOpenConversation: _openConversation),
    );
  }

  void _newChat() {
    _voice.cancel();
    FocusManager.instance.primaryFocus?.unfocus();
    _input.clear();
    ref.read(chatProvider.notifier).clear();
    setState(() {});
  }

  void _voiceFailed() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          t(
            'Sesle yazma kullanılamadı. Mikrofon ve konuşma tanıma izinlerini kontrol et; cihazında İngilizce ses tanıma etkin olmalı.',
            'Voice typing is unavailable. Check microphone and speech permissions, and enable English recognition on your device.',
          ),
        ),
      ),
    );
  }

  Future<void> _toggleVoice() async {
    if (_voiceStarting) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (_voice.listening) {
      await _voice.stop();
      if (mounted) setState(() {});
      return;
    }
    setState(() => _voiceStarting = true);
    try {
      await _voice.start(
        onText: (text) {
          if (!mounted) return;
          final draft = text.length > 2000 ? text.substring(0, 2000) : text;
          _input.value = TextEditingValue(
            text: draft,
            selection: TextSelection.collapsed(offset: draft.length),
          );
        },
        onStatus: () {
          if (mounted) setState(() {});
        },
        onError: _voiceFailed,
      );
    } catch (_) {
      _voiceFailed();
    } finally {
      if (mounted) setState(() => _voiceStarting = false);
    }
  }

  Future<void> _speak(String text) async {
    _voice.cancel();
    try {
      await const PronunciationService().speak(text);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              t(
                'Sesli okuma bu cihazda kullanılamıyor.',
                'Read aloud is unavailable on this device.',
              ),
            ),
          ),
        );
      }
    }
  }

  void _openConversation(String id) {
    _voice.cancel();
    _input.clear();
    FocusManager.instance.primaryFocus?.unfocus();
    ref.read(chatProvider.notifier).open(id);
  }

  void _retryConnection() {
    ref.invalidate(chatConnectionProvider);
    ref.read(chatProvider.notifier).send();
  }

  void _retryStorage(String errorCode) {
    final controller = ref.read(chatProvider.notifier);
    if (errorCode == 'load') {
      controller.reload();
    } else {
      controller.retrySave();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(chatProvider);
    final connection = ref.watch(chatConnectionProvider);
    final language = ref.watch(
      learningProvider.select((learning) => learning.asData?.value.language),
    );
    final turkish = language == null || language == 'tr';
    final dark = ChatPalette.dark(context);
    final hasMessages = state.messages.isNotEmpty;
    final storageError = state.storageError;
    final connectionError = state.error;
    final canStartNewChat =
        !state.sending && !state.loading && storageError == null;
    ref.listen(chatProvider, (previous, next) {
      if (previous?.sending == true && !next.sending) {
        ref.invalidate(chatConnectionProvider);
      }
      if (previous?.messages == next.messages &&
          previous?.activeId == next.activeId) {
        return;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _scroll.hasClients) {
          _scroll.animateTo(
            next.messages.length == 2 && next.messages.last.definition != null
                ? 0
                : _scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
          );
        }
      });
    });
    return Scaffold(
      backgroundColor: dark ? const Color(0xFF1D192B) : const Color(0xFFF8F5FC),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: dark
                ? [
                    const Color(0xFF241E36),
                    const Color(0xFF1D192B),
                    const Color(0xFF2A213C),
                  ]
                : [
                    const Color(0xFFFCFAFF),
                    const Color(0xFFEEE9F8),
                    const Color(0xFFF9F5FB),
                  ],
          ),
        ),
        child: SafeArea(
          bottom: true,
          child: Column(
            children: [
              ChatHeader(
                turkish: turkish,
                hasMessages: hasMessages,
                ready: connection.asData?.value == true,
                checking: connection.isLoading,
                onBack: canStartNewChat ? _newChat : null,
                onRefreshConnection: () =>
                    ref.invalidate(chatConnectionProvider),
                onHistory: _showHistory,
                onSettings: state.sending ? null : _showSettings,
              ),
              Expanded(
                child: state.loading
                    ? const Center(child: CircularProgressIndicator())
                    : hasMessages
                    ? ChatMessageList(
                        messages: state.messages,
                        scrollController: _scroll,
                        turkish: turkish,
                        sending: state.sending,
                        reactionsEnabled:
                            !state.sending && storageError == null,
                        onSpeak: _speak,
                        onFeedback: (index, feedback) => ref
                            .read(chatProvider.notifier)
                            .react(index, feedback: feedback),
                        onBookmark: (index) => ref
                            .read(chatProvider.notifier)
                            .react(index, bookmark: true),
                      )
                    : ChatWelcome(
                        turkish: turkish,
                        enabled: storageError == null,
                        onAskWord: _askWord,
                        onPracticePronunciation: _practicePronunciation,
                        onOpenGames: _openGames,
                        onSend: _send,
                      ),
              ),
              if (storageError != null || connectionError != null)
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * .3,
                  ),
                  child: SingleChildScrollView(
                    child: storageError != null
                        ? ChatStorageNotice(
                            turkish: turkish,
                            loadFailed: storageError == 'load',
                            onRetry: state.sending
                                ? null
                                : () => _retryStorage(storageError),
                          )
                        : ChatConnectionNotice(
                            turkish: turkish,
                            errorCode: connectionError!,
                            onRetry: _retryConnection,
                            onSettings: _showSettings,
                          ),
                  ),
                ),
              if (hasMessages)
                ChatComposer(
                  input: _input,
                  turkish: turkish,
                  enabled: canStartNewChat && connectionError == null,
                  sending: state.sending,
                  listening: _voice.listening,
                  voiceStarting: _voiceStarting,
                  onNewChat: canStartNewChat ? _newChat : null,
                  onSend: _send,
                  onToggleVoice: _toggleVoice,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
