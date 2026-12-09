import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../../auth/presentation/auth_controller.dart';
import '../../learning/presentation/learning_controller.dart';
import '../data/chat_service.dart';
import '../data/sqlite_chat_repository.dart';
import '../domain/chat_conversation.dart';
import '../domain/chat_repository.dart';

final chatServiceProvider = Provider((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return ChatService(client);
});

final chatRepositoryProvider = FutureProvider<ChatRepository>((ref) async {
  final repository = await SqliteChatRepository.open();
  if (!ref.mounted) {
    await repository.db.close();
    throw StateError('Chat storage disposed');
  }
  ref.onDispose(() => unawaited(repository.db.close()));
  return repository;
}, retry: (_, _) => null);

final chatConnectionProvider = FutureProvider.autoDispose<bool>((ref) {
  final refresh = Timer(const Duration(seconds: 30), ref.invalidateSelf);
  ref.onDispose(refresh.cancel);
  final address =
      ref.watch(
        learningProvider.select(
          (learning) => learning.asData?.value.settings['chatAddress'],
        ),
      ) ??
      defaultChatAddress;
  return ref.watch(chatServiceProvider).ready(address);
}, retry: (_, _) => null);

String get defaultChatAddress =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android
    ? 'http://10.0.2.2:8765'
    : 'http://127.0.0.1:8765';

class ChatState {
  const ChatState({
    this.messages = const [],
    this.history = const [],
    this.activeId,
    this.sending = false,
    this.loading = false,
    this.error,
    this.storageError,
  });
  final List<ChatMessage> messages;
  final List<ChatConversation> history;
  final String? activeId;
  final bool sending, loading;
  final String? error, storageError;
}

final chatProvider = NotifierProvider<ChatController, ChatState>(
  ChatController.new,
);

class ChatController extends Notifier<ChatState> {
  int _generation = 0;
  String? _account;

  @override
  ChatState build() {
    final auth = ref.watch(
      authControllerProvider.select(
        (auth) => (
          auth.asData?.value.email,
          auth.asData?.value.authenticated,
          auth.asData?.value.isGuest,
        ),
      ),
    );
    final generation = ++_generation;
    _account = auth.$3 == true ? ':guest:' : (auth.$2 == true ? auth.$1 : null);
    if (_account == null) return const ChatState();
    final account = _account!;
    unawaited(Future(() => _load(generation, account)));
    return const ChatState(loading: true);
  }

  bool _current(int generation) => ref.mounted && generation == _generation;

  Future<void> _load(int generation, String account) async {
    if (!_current(generation)) return;
    try {
      final repository = await ref.read(chatRepositoryProvider.future);
      final history = await repository.load(account);
      if (_current(generation)) state = ChatState(history: history);
    } catch (_) {
      if (_current(generation)) {
        state = const ChatState(storageError: 'load');
      }
    }
  }

  Future<void> reload() async {
    if (state.sending || _account == null) return;
    ref.invalidate(chatRepositoryProvider);
    state = const ChatState(loading: true);
    await _load(_generation, _account!);
  }

  void clear() {
    if (!state.sending && !state.loading && state.storageError == null) {
      state = ChatState(
        history: state.history,
        storageError: state.storageError,
      );
    }
  }

  void open(String id) {
    if (state.sending || state.loading || state.storageError != null) return;
    final conversation = state.history.where((c) => c.id == id).firstOrNull;
    if (conversation == null) return;
    state = ChatState(
      history: state.history,
      activeId: id,
      messages: conversation.messages,
      error: conversation.pending ? 'interrupted' : null,
    );
  }

  Future<void> delete(String id) async {
    if (state.sending ||
        state.loading ||
        _account == null ||
        state.storageError != null) {
      return;
    }
    final generation = _generation;
    final account = _account!;
    final before = state;
    state = ChatState(
      history: before.history,
      messages: before.messages,
      activeId: before.activeId,
      error: before.error,
      sending: true,
    );
    try {
      await (await ref.read(chatRepositoryProvider.future)).delete(account, id);
      if (!_current(generation)) return;
      state = ChatState(
        history: before.history.where((c) => c.id != id).toList(),
        messages: before.activeId == id ? const [] : before.messages,
        activeId: before.activeId == id ? null : before.activeId,
        error: before.activeId == id ? null : before.error,
      );
    } catch (_) {
      if (_current(generation)) {
        state = before;
        rethrow;
      }
    }
  }

  List<ChatConversation> _history(ChatConversation conversation) => [
    conversation,
    ...state.history.where((c) => c.id != conversation.id),
  ];

  Future<void> send([String? text, String? wordQuery]) async {
    if (state.sending ||
        state.loading ||
        _account == null ||
        state.storageError != null) {
      return;
    }
    final content = text?.trim();
    if (text != null &&
        (content!.isEmpty || content.length > 2000 || state.error != null)) {
      return;
    }
    if (text == null && (state.error == null || state.messages.isEmpty)) return;
    final messages = [
      ...state.messages,
      if (content != null) ChatMessage('user', content, wordQuery: wordQuery),
    ];
    final generation = _generation;
    final account = _account!;
    final id =
        state.activeId ??
        '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}-${Random.secure().nextInt(1 << 32).toRadixString(36)}';
    final pending = ChatConversation(
      id: id,
      updatedAt: DateTime.now(),
      messages: messages,
      pending: true,
    );
    state = ChatState(
      messages: messages,
      history: state.history,
      activeId: id,
      sending: true,
    );
    ChatRepository repository;
    try {
      repository = await ref.read(chatRepositoryProvider.future);
      // Save the user's message before asking the model so interrupted replies can be retried.
      await repository.save(account, pending);
      if (!_current(generation)) return;
      state = ChatState(
        messages: messages,
        history: _history(pending),
        activeId: id,
        sending: true,
      );
    } catch (_) {
      if (_current(generation)) {
        state = ChatState(
          messages: messages,
          history: state.history,
          activeId: id,
          error: 'unsaved',
          storageError: 'save',
        );
      }
      return;
    }
    try {
      final learning = await ref.read(learningProvider.future);
      if (!_current(generation)) return;
      final reply = await ref
          .read(chatServiceProvider)
          .reply(
            address: learning.settings['chatAddress'] ?? defaultChatAddress,
            level: learning.level,
            corrections: learning.settings['chatCorrections'] != 'false',
            messages: messages,
          );
      if (!_current(generation)) return;
      final completed = ChatConversation(
        id: id,
        updatedAt: DateTime.now(),
        messages: [...messages, reply],
      );
      try {
        await repository.save(account, completed);
        if (_current(generation)) {
          state = ChatState(
            messages: completed.messages,
            history: _history(completed),
            activeId: id,
          );
        }
      } catch (_) {
        if (_current(generation)) {
          // Keep the received reply on screen and allow a storage-only retry.
          state = ChatState(
            messages: completed.messages,
            history: _history(completed),
            activeId: id,
            storageError: 'save',
          );
        }
      }
    } catch (error) {
      if (_current(generation)) {
        state = ChatState(
          messages: messages,
          history: state.history,
          activeId: id,
          error: error is ChatFailure
              ? error.code
              : error is TimeoutException
              ? 'timeout'
              : 'connection',
        );
      }
    }
  }

  Future<void> react(
    int index, {
    String? feedback,
    bool bookmark = false,
  }) async {
    if (state.sending ||
        state.loading ||
        state.storageError != null ||
        _account == null ||
        state.activeId == null ||
        index < 0 ||
        index >= state.messages.length) {
      return;
    }
    final message = state.messages[index];
    if (message.definition == null) return;
    final messages = [...state.messages];
    messages[index] = ChatMessage(
      message.role,
      message.content,
      definition: message.definition,
      wordQuery: message.wordQuery,
      feedback: bookmark
          ? message.feedback
          : (message.feedback == feedback ? null : feedback),
      bookmarked: bookmark ? !message.bookmarked : message.bookmarked,
    );
    final conversation = ChatConversation(
      id: state.activeId!,
      updatedAt: state.history
          .firstWhere((c) => c.id == state.activeId)
          .updatedAt,
      messages: messages,
      pending: state.error != null,
    );
    final generation = _generation;
    final account = _account!;
    state = ChatState(
      messages: messages,
      history: _history(conversation),
      activeId: conversation.id,
      error: state.error,
      sending: true,
    );
    try {
      await (await ref.read(
        chatRepositoryProvider.future,
      )).save(account, conversation);
      if (_current(generation)) {
        state = ChatState(
          messages: messages,
          history: state.history,
          activeId: conversation.id,
          error: state.error,
        );
      }
    } catch (_) {
      if (_current(generation)) {
        state = ChatState(
          messages: messages,
          history: state.history,
          activeId: conversation.id,
          error: state.error,
          storageError: 'save',
        );
      }
    }
  }

  Future<void> retrySave() async {
    if (state.sending || _account == null || state.messages.isEmpty) return;
    final before = state;
    final generation = _generation;
    final account = _account!;
    final conversation = ChatConversation(
      id: before.activeId!,
      updatedAt: DateTime.now(),
      messages: before.messages,
      pending: before.messages.last.role == 'user',
    );
    state = ChatState(
      messages: before.messages,
      history: before.history,
      activeId: before.activeId,
      error: before.error,
      sending: true,
    );
    try {
      await (await ref.read(
        chatRepositoryProvider.future,
      )).save(account, conversation);
      if (_current(generation)) {
        state = ChatState(
          messages: before.messages,
          history: _history(conversation),
          activeId: before.activeId,
          error: conversation.pending ? 'interrupted' : null,
        );
      }
    } catch (_) {
      if (_current(generation)) {
        state = ChatState(
          messages: before.messages,
          history: before.history,
          activeId: before.activeId,
          error: before.error,
          storageError: 'save',
        );
      }
    }
  }
}
