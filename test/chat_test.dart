import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:wordly/app/app.dart';
import 'package:wordly/app/router/app_router.dart';
import 'package:wordly/features/auth/presentation/auth_controller.dart';
import 'package:wordly/features/chat/data/chat_service.dart';
import 'package:wordly/features/chat/data/voice_input_service.dart';
import 'package:wordly/features/chat/domain/chat_repository.dart';
import 'package:wordly/features/chat/domain/chat_conversation.dart';
import 'package:wordly/features/chat/presentation/chat_controller.dart';
import 'package:wordly/features/chat/presentation/chat_screen.dart';
import 'package:wordly/features/chat/presentation/widgets/pronunciation_screen.dart';
import 'package:wordly/features/learning/presentation/learning_controller.dart';
import 'package:wordly/features/words/presentation/providers/word_catalog_providers.dart';
import 'auth_fixtures.dart';
import 'widget_test.dart' show FixtureWordRepository, MemoryLearningRepository;

class MemoryChatRepository implements ChatRepository {
  final saved = <String, Map<String, ChatConversation>>{};
  bool failSave = false;
  @override
  Future<List<ChatConversation>> load(String account) async =>
      (saved[account]?.values.toList() ?? [])
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  @override
  Future<void> save(String account, ChatConversation conversation) async {
    if (failSave) throw StateError('Storage unavailable');
    (saved[account] ??= {})[conversation.id] = conversation;
  }

  @override
  Future<void> delete(String account, String id) async =>
      saved[account]?.remove(id);
}

class FakeVoiceInput extends VoiceInputService {
  bool active = false;
  bool failStart = false;
  void Function()? status;
  @override
  bool get listening => active;
  @override
  Future<void> start({
    required void Function(String) onText,
    required void Function() onStatus,
    required void Function() onError,
    void Function(double)? onSoundLevel,
  }) async {
    if (failStart) throw StateError('Microphone unavailable');
    active = true;
    onSoundLevel?.call(6);
    status = onStatus;
    onStatus();
    onText('I would like a cup of tea.');
  }

  @override
  Future<void> stop() async {
    active = false;
    status?.call();
  }

  @override
  void cancel() {
    active = false;
  }
}

void main() {
  setUpAll(() => initializeDateFormatting('tr'));

  Future<ProviderContainer> mount(
    WidgetTester tester,
    MockClient client, {
    MemoryChatRepository? chats,
    VoiceInputService? voice,
  }) async {
    final repo = MemoryLearningRepository()..preferences['onboarded'] = 'true';
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          signedInAuth,
          if (voice != null) voiceInputProvider.overrideWithValue(voice),
          chatConnectionProvider.overrideWith((ref) async => true),
          chatRepositoryProvider.overrideWith(
            (ref) async => chats ?? MemoryChatRepository(),
          ),
          wordRepositoryProvider.overrideWithValue(FixtureWordRepository()),
          learningRepositoryProvider.overrideWith((ref) async => repo),
          chatServiceProvider.overrideWithValue(ChatService(client)),
        ],
        child: const RepaintBoundary(
          key: ValueKey('chat-design-preview'),
          child: WordlyApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(WordlyApp)));
  }

  testWidgets(
    'Raised center button opens chat and keeps tab and conversation state',
    (tester) async {
      final requests = <Map<String, dynamic>>[];
      final client = MockClient((request) async {
        requests.add(jsonDecode(request.body) as Map<String, dynamic>);
        return http.Response(
          jsonEncode({'reply': 'Hi! What did you do today?'}),
          200,
        );
      });
      final container = await mount(tester, client);
      container.read(routerProvider).go('/words');
      await tester.pumpAndSettle();
      final button = find.byKey(const ValueKey('open-chat'));
      final bar = tester.element(find.byType(NavigationBar));
      expect(
        tester.getCenter(button).dx,
        tester.view.physicalSize.width / tester.view.devicePixelRatio / 2,
      );
      expect(
        tester.getTopLeft(button).dy,
        lessThan(tester.getTopLeft(find.byType(NavigationBar)).dy),
      );
      await tester.tap(button);
      await tester.pump();
      expect(find.byType(ChatScreen), findsOneWidget);
      // The chat must occupy the page on the first frame, without a slide-in.
      expect(tester.getTopLeft(find.byType(ChatScreen)).dx, 0);
      expect(tester.element(find.byType(NavigationBar)), same(bar));
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        2,
      );
      expect(container.read(routerProvider).canPop(), isFalse);
      expect(find.byType(BackButton), findsNothing);
      expect(find.byIcon(Icons.chevron_left_rounded), findsNothing);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('open-chat-history')));
      await tester.pumpAndSettle();
      expect(find.text('Henüz kayıtlı sohbetin yok.'), findsOneWidget);
      await tester.tap(find.byTooltip('Geçmişi kapat'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.text('Günlük konuşma pratiği yap'));
      await tester.pumpAndSettle();
      requests.clear();
      expect(
        tester.getBottomLeft(find.byType(TextField)).dy,
        lessThan(tester.getTopLeft(find.byType(NavigationBar)).dy),
      );
      await tester.enterText(find.byType(TextField), 'Hello Wordly!');
      await tester.pump();
      await tester.tap(find.byTooltip('Gönder'));
      await tester.pumpAndSettle();
      expect(find.text('Hi! What did you do today?'), findsNWidgets(2));
      expect(requests.single['level'], 'A1');
      expect(
        (requests.single['messages'] as List).last['content'],
        'Hello Wordly!',
      );
      await tester.tap(find.text('Kelimeler'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        1,
      );
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text('Hello Wordly!'), findsOneWidget);
      final conversationId = container.read(chatProvider).activeId!;
      await tester.tap(find.byTooltip('Sohbet başlangıcına dön'));
      await tester.pumpAndSettle();
      expect(find.text('Bir kelimenin anlamını sor'), findsOneWidget);
      expect(container.read(chatProvider).messages, isEmpty);
      expect(container.read(chatProvider).history.single.id, conversationId);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        2,
      );
      container.read(chatProvider.notifier).open(conversationId);
      await tester.pumpAndSettle();
      expect(find.text('Hello Wordly!'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Failed send retries without duplicating the user message', (
    tester,
  ) async {
    var calls = 0;
    final histories = <List<dynamic>>[];
    await mount(
      tester,
      MockClient((request) async {
        histories.add((jsonDecode(request.body) as Map)['messages'] as List);
        calls++;
        return calls == 1
            ? http.Response('{"error":"model_unavailable"}', 503)
            : http.Response('{"reply":"Hello! How are you?"}', 200);
      }),
    );
    await tester.tap(find.byKey(const ValueKey('open-chat')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Günlük konuşma pratiği yap'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Günlük konuşma pratiği yap'));
    await tester.pumpAndSettle();
    expect(
      find.text('Bilgisayarda Ollama’nın açık olduğundan emin ol.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(histories[0], histories[1]);
    expect(find.text('Hello! How are you?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Chat settings validate address and persist corrections on a small screen',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final container = await mount(
        tester,
        MockClient((_) async => http.Response('{}', 200)),
      );
      await tester.tap(find.byKey(const ValueKey('open-chat')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Sohbet ayarları'));
      await tester.pumpAndSettle();
      final address = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(address, 'not-an-address');
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(
        find.text('Geçerli bir http:// veya https:// adresi yaz.'),
        findsOneWidget,
      );
      await tester.enterText(address, 'http://192.168.1.20:8765');
      await tester.ensureVisible(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Switch));
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(
        container.read(learningProvider).requireValue.settings['chatAddress'],
        'http://192.168.1.20:8765',
      );
      expect(
        container
            .read(learningProvider)
            .requireValue
            .settings['chatCorrections'],
        'false',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Signing out clears chat and ignores an outstanding model reply',
    (tester) async {
      final pending = Completer<http.Response>();
      final container = await mount(tester, MockClient((_) => pending.future));
      container.read(chatProvider);
      await tester.pumpAndSettle();
      final send = container.read(chatProvider.notifier).send('Hello!');
      await tester.pump();
      expect(container.read(chatProvider).sending, isTrue);
      container.read(authControllerProvider.notifier).signOut();
      await tester.pumpAndSettle();
      expect(container.read(chatProvider).messages, isEmpty);
      pending.complete(http.Response('{"reply":"A late reply"}', 200));
      await send;
      await tester.pumpAndSettle();
      expect(container.read(chatProvider).messages, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Saved conversations survive app restart and can continue with original history',
    (tester) async {
      final chats = MemoryChatRepository();
      final requests = <List<dynamic>>[];
      final client = MockClient((request) async {
        requests.add((jsonDecode(request.body) as Map)['messages'] as List);
        return http.Response('{"reply":"What did you order?"}', 200);
      });
      var container = await mount(tester, client, chats: chats);
      await tester.tap(find.byKey(const ValueKey('open-chat')));
      await tester.pumpAndSettle();
      await container
          .read(chatProvider.notifier)
          .send('A conversation about tea');
      await tester.pumpAndSettle();
      final firstId = container.read(chatProvider).activeId!;
      await tester.tap(find.byTooltip('Yeni sohbet'));
      await tester.pumpAndSettle();
      await container
          .read(chatProvider.notifier)
          .send('A conversation about travel');
      await tester.pumpAndSettle();
      expect(container.read(chatProvider).history, hasLength(2));
      final secondId = container.read(chatProvider).activeId!;
      expect(find.byKey(ValueKey('conversation-$firstId')), findsNothing);
      expect(find.text('Önceki sohbetler'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      container = await mount(tester, client, chats: chats);
      await tester.tap(find.byKey(const ValueKey('open-chat')));
      await tester.pumpAndSettle();
      expect(container.read(chatProvider).history, hasLength(2));
      await tester.tap(find.byKey(const ValueKey('open-chat-history')));
      await tester.pumpAndSettle();
      final previous = find.byKey(ValueKey('conversation-$firstId'));
      expect(
        tester.getTopLeft(find.byKey(ValueKey('conversation-$secondId'))).dy,
        lessThan(tester.getTopLeft(previous).dy),
      );
      await tester.ensureVisible(previous);
      await tester.tap(previous);
      await tester.pumpAndSettle();
      expect(find.text('A conversation about tea'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'I ordered green tea.');
      await tester.pump();
      await tester.tap(find.byTooltip('Gönder'));
      await tester.pumpAndSettle();
      expect(requests.last.map((m) => m['role']), [
        'user',
        'assistant',
        'user',
      ]);
      expect(requests.last.first['content'], 'A conversation about tea');
      expect(container.read(chatProvider).history.first.id, firstId);
      expect(
        chats.saved['fixture@wordly.test']![firstId]!.messages,
        hasLength(4),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Interrupted conversations are restored and retried without duplicate messages',
    (tester) async {
      final chats = MemoryChatRepository();
      chats.saved['fixture@wordly.test'] = {
        'pending': ChatConversation(
          id: 'pending',
          updatedAt: DateTime.now(),
          messages: [const ChatMessage('user', 'Hello again')],
          pending: true,
        ),
      };
      await mount(
        tester,
        MockClient((request) async {
          expect((jsonDecode(request.body) as Map)['messages'], hasLength(1));
          return http.Response('{"reply":"Welcome back!"}', 200);
        }),
        chats: chats,
      );
      await tester.tap(find.byKey(const ValueKey('open-chat')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('open-chat-history')));
      await tester.pumpAndSettle();
      final previous = find.byKey(const ValueKey('conversation-pending'));
      await tester.ensureVisible(previous);
      await tester.tap(previous);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tekrar dene'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back!'), findsOneWidget);
      expect(chats.saved['fixture@wordly.test']!['pending']!.pending, isFalse);
    },
  );

  testWidgets(
    'A failed save keeps the message and retries storage before contacting the model',
    (tester) async {
      final chats = MemoryChatRepository()..failSave = true;
      var calls = 0;
      final container = await mount(
        tester,
        MockClient((request) async {
          calls++;
          return http.Response('{"reply":"Hello!"}', 200);
        }),
        chats: chats,
      );
      await tester.tap(find.byKey(const ValueKey('open-chat')));
      await tester.pumpAndSettle();
      await container.read(chatProvider.notifier).send('Keep this message');
      await tester.pumpAndSettle();
      expect(calls, 0);
      expect(find.text('Keep this message'), findsOneWidget);
      expect(container.read(chatProvider).storageError, 'save');
      chats.failSave = false;
      await tester.tap(find.text('Yeniden dene'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tekrar dene'));
      await tester.pumpAndSettle();
      expect(calls, 1);
      expect(
        chats.saved['fixture@wordly.test']!.values.single.messages,
        hasLength(2),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'A received reply can be saved again without generating another response',
    (tester) async {
      final chats = MemoryChatRepository();
      var calls = 0;
      final container = await mount(
        tester,
        MockClient((request) async {
          calls++;
          chats.failSave = true;
          return http.Response('{"reply":"A reply worth keeping"}', 200);
        }),
        chats: chats,
      );
      await tester.tap(find.byKey(const ValueKey('open-chat')));
      await tester.pumpAndSettle();
      await container.read(chatProvider.notifier).send('Hello');
      await tester.pumpAndSettle();
      expect(find.text('A reply worth keeping'), findsOneWidget);
      expect(container.read(chatProvider).storageError, 'save');
      chats.failSave = false;
      await tester.tap(find.text('Yeniden dene'));
      await tester.pumpAndSettle();
      expect(calls, 1);
      expect(
        chats.saved['fixture@wordly.test']!.values.single.messages.last.content,
        'A reply worth keeping',
      );
      expect(container.read(chatProvider).storageError, isNull);
    },
  );

  testWidgets(
    'Deleting a saved conversation requires confirmation and keeps the other chats',
    (tester) async {
      final chats = MemoryChatRepository();
      chats.saved['fixture@wordly.test'] = {
        for (final id in ['first', 'second'])
          id: ChatConversation(
            id: id,
            updatedAt: DateTime.now(),
            messages: [
              ChatMessage('user', '$id chat'),
              const ChatMessage('assistant', 'Hi'),
            ],
          ),
      };
      await mount(
        tester,
        MockClient((_) async => http.Response('{}', 200)),
        chats: chats,
      );
      await tester.tap(find.byKey(const ValueKey('open-chat')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('open-chat-history')));
      await tester.pumpAndSettle();
      final previous = find.byKey(const ValueKey('conversation-first'));
      await tester.ensureVisible(previous);
      final delete = find.descendant(
        of: previous,
        matching: find.byTooltip('Sohbeti sil'),
      );
      await tester.tap(delete);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(chats.saved['fixture@wordly.test'], hasLength(2));
      await tester.tap(delete);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sil'));
      await tester.pumpAndSettle();
      expect(chats.saved['fixture@wordly.test']!.keys, ['second']);
      expect(find.byKey(const ValueKey('conversation-first')), findsNothing);
      expect(find.byKey(const ValueKey('conversation-second')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('History fits a narrow screen with large text and the keyboard', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final chats = MemoryChatRepository();
    chats.saved['fixture@wordly.test'] = {
      for (final id in ['first', 'second'])
        id: ChatConversation(
          id: id,
          updatedAt: DateTime.now(),
          messages: [
            ChatMessage('user', '$id chat'),
            const ChatMessage('assistant', 'Hi'),
          ],
        ),
    };
    await mount(
      tester,
      MockClient((_) async => http.Response('{}', 200)),
      chats: chats,
    );
    await tester.tap(find.byKey(const ValueKey('open-chat')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-chat-history')));
    await tester.pumpAndSettle();
    final previous = find.byKey(const ValueKey('conversation-first'));
    await tester.ensureVisible(previous);
    await tester.tap(previous);
    await tester.pumpAndSettle();
    expect(find.text('Önceki sohbetler'), findsNothing);
    expect(tester.takeException(), isNull);
    tester.view.viewInsets = const FakeViewPadding(bottom: 250);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Voice typing creates an editable draft and waits for Send', (
    tester,
  ) async {
    final voice = FakeVoiceInput();
    final requests = <Map<String, dynamic>>[];
    await mount(
      tester,
      MockClient((request) async {
        requests.add(jsonDecode(request.body) as Map<String, dynamic>);
        return http.Response('{"reply":"Of course! What kind of tea?"}', 200);
      }),
      voice: voice,
    );
    await tester.tap(find.byKey(const ValueKey('open-chat')));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Sesle yaz'), findsNothing);
    await tester.tap(find.text('Günlük konuşma pratiği yap'));
    await tester.pumpAndSettle();
    requests.clear();
    await tester.tap(find.byTooltip('Sesle yaz'));
    await tester.pumpAndSettle();
    expect(requests, isEmpty);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'I would like a cup of tea.',
    );
    await tester.tap(find.byTooltip('Dinlemeyi bitir'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Gönder'));
    await tester.pumpAndSettle();
    expect(requests, hasLength(1));
    expect(
      (requests.single['messages'] as List).last['content'],
      'I would like a cup of tea.',
    );
  });

  testWidgets(
    'Pronunciation listens, reviews speech, and sends only confirmed text',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
      tester.view.viewPadding = const FakeViewPadding(top: 47, bottom: 34);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      if (const bool.fromEnvironment('EXPORT_PRONUNCIATION_PREVIEW')) {
        await tester.runAsync(() async {
          final font = File('/System/Library/Fonts/SFNS.ttf');
          if (font.existsSync()) {
            await (FontLoader('Roboto')..addFont(
                  Future.value(ByteData.sublistView(await font.readAsBytes())),
                ))
                .load();
          }
          await (FontLoader('MaterialIcons')
                ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
              .load();
        });
      }
      final voice = FakeVoiceInput();
      final requests = <Map<String, dynamic>>[];
      final container = await mount(
        tester,
        MockClient((request) async {
          requests.add(jsonDecode(request.body) as Map<String, dynamic>);
          return http.Response(
            '{"reply":"Try TEA with a long ee sound. Say: a cup of tea."}',
            200,
          );
        }),
        voice: voice,
      );
      await tester.tap(find.byKey(const ValueKey('open-chat')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Telaffuz çalışalım'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('pronunciation-screen')),
        findsOneWidget,
      );
      expect(find.byType(Dialog), findsNothing);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text('Konuşmak için dokun'), findsOneWidget);
      expect(find.text('1/10'), findsOneWidget);
      expect(voice.active, isFalse);
      expect(requests, isEmpty);
      expect(container.read(chatProvider).messages, isEmpty);
      if (const bool.fromEnvironment('EXPORT_PRONUNCIATION_PREVIEW')) {
        await tester.runAsync(
          () => precacheImage(
            const AssetImage('assets/images/robot.png'),
            tester.element(find.byKey(const ValueKey('pronunciation-screen'))),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));
        await tester.runAsync(() async {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(const ValueKey('chat-design-preview')),
          );
          final image = await boundary.toImage(pixelRatio: 2);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          await File(
            '.local-assistant/pronunciation-preview.png',
          ).writeAsBytes(data!.buffer.asUint8List());
          image.dispose();
        });
      }
      await tester.tap(find.byKey(const ValueKey('pronunciation-microphone')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Wordly Dinliyor…'), findsOneWidget);
      expect(voice.active, isTrue);
      await tester.tap(find.byTooltip('Dinlemeyi durdur'));
      await tester.pumpAndSettle();
      expect(voice.active, isFalse);
      expect(requests, isEmpty);
      final input = find.byKey(const ValueKey('pronunciation-transcript'));
      expect(
        tester.widget<TextField>(input).controller!.text,
        'I would like a cup of tea.',
      );
      await tester.ensureVisible(find.text('Sonraki soru'));
      await tester.tap(find.text('Sonraki soru'));
      await tester.pumpAndSettle();
      expect(find.text('2/10'), findsOneWidget);
      expect(find.text('What is your favorite food?'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('pronunciation-transcript')),
        findsNothing,
      );
      expect(requests, isEmpty);
      await tester.ensureVisible(
        find.byKey(const ValueKey('pronunciation-microphone')),
      );
      await tester.tap(find.byKey(const ValueKey('pronunciation-microphone')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byTooltip('Dinlemeyi durdur'));
      await tester.pumpAndSettle();
      await tester.enterText(input, 'A cup of tea');
      await tester.pump();
      await tester.ensureVisible(find.text('Telaffuz ipuçlarını göster'));
      await tester.tap(find.text('Telaffuz ipuçlarını göster'));
      await tester.pumpAndSettle();
      expect(requests, hasLength(1));
      expect(
        (requests.single['messages'] as List).single['content'],
        contains('A cup of tea'),
      );
      expect(container.read(chatProvider).messages, hasLength(2));
      expect(voice.active, isFalse);
      await tester.tap(find.byTooltip('Sohbet başlangıcına dön'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Telaffuz çalışalım'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byTooltip('Telaffuz çalışmasını kapat'));
      await tester.pumpAndSettle();
      expect(voice.active, isFalse);
      expect(requests, hasLength(1));
      expect(find.text('Telaffuz çalışalım'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Pronunciation completes ten questions and can restart without sending chat',
    (tester) async {
      final voice = FakeVoiceInput();
      await tester.pumpWidget(
        MaterialApp(
          home: PronunciationScreen(
            voice: voice,
            turkish: true,
            onSpeak: (_) async {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (var question = 1; question <= 10; question++) {
        expect(find.text('$question/10'), findsOneWidget);
        final microphone = find.byKey(
          const ValueKey('pronunciation-microphone'),
        );
        await tester.ensureVisible(microphone);
        await tester.tap(microphone);
        await tester.pump();
        await tester.tap(find.byTooltip('Dinlemeyi durdur'));
        await tester.pumpAndSettle();
        final next = find.text(
          question == 10 ? 'Pratiği tamamla' : 'Sonraki soru',
        );
        await tester.ensureVisible(next);
        await tester.tap(next);
        await tester.pumpAndSettle();
      }
      expect(find.text('Harika iş çıkardın!'), findsOneWidget);
      expect(voice.active, isFalse);
      await tester.ensureVisible(find.text('Yeniden çalış'));
      await tester.tap(find.text('Yeniden çalış'));
      await tester.pumpAndSettle();
      expect(find.text('1/10'), findsOneWidget);
      expect(find.text('Konuşmak için dokun'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Unavailable microphone offers retry and typed pronunciation practice',
    (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final voice = FakeVoiceInput()..failStart = true;
      final requests = <String>[];
      await mount(
        tester,
        MockClient((request) async {
          requests.add(request.body);
          return http.Response('{"reply":"Try again slowly."}', 200);
        }),
        voice: voice,
      );
      await tester.tap(find.byKey(const ValueKey('open-chat')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Telaffuz çalışalım'));
      await tester.tap(find.text('Telaffuz çalışalım'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('pronunciation-microphone')),
      );
      await tester.tap(find.byKey(const ValueKey('pronunciation-microphone')));
      await tester.pumpAndSettle();
      expect(find.text('Seni duyamadım'), findsOneWidget);
      expect(requests, isEmpty);
      await tester.ensureVisible(find.text('Tekrar dinle'));
      voice.failStart = false;
      await tester.tap(find.text('Tekrar dinle'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(voice.active, isTrue);
      await tester.ensureVisible(find.byTooltip('Dinlemeyi durdur'));
      await tester.tap(find.byTooltip('Dinlemeyi durdur'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('pronunciation-transcript')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Reference chat offers six working practice topics', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(top: 47, bottom: 34);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);
    if (const bool.fromEnvironment('EXPORT_CHAT_PREVIEW') ||
        const bool.fromEnvironment('EXPORT_WORD_QUERY_PREVIEW')) {
      await tester.runAsync(() async {
        final font = File('/System/Library/Fonts/SFNS.ttf');
        if (font.existsSync()) {
          final bytes = await font.readAsBytes();
          await (FontLoader(
            'Roboto',
          )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
        }
        await (FontLoader(
          'MaterialIcons',
        )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
      });
    }
    final requests = <Map<String, dynamic>>[];
    final definition = WordDefinition(
      word: 'opportunity',
      pronunciation: '/ˌɒpəˈtjuːnəti/',
      partOfSpeech: 'Noun',
      meaning: 'fırsat',
      examples: const [
        WordExample(
          'This is a great opportunity for you.',
          'Bu senin için harika bir fırsat.',
        ),
        WordExample(
          'She didn’t want to miss the opportunity.',
          'Fırsatı kaçırmak istemiyordu.',
        ),
      ],
    );
    final chats = MemoryChatRepository();
    final container = await mount(
      tester,
      MockClient((request) async {
        requests.add(jsonDecode(request.body) as Map<String, dynamic>);
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'reply': definition.plainText,
              'definition': definition.toJson(),
            }),
          ),
          200,
        );
      }),
      chats: chats,
    );
    await tester.tap(find.byKey(const ValueKey('open-chat')));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(find.byTooltip('Sesle yaz'), findsNothing);
    expect(tester.getBottomLeft(find.byType(ChatScreen)).dy, 844);
    expect(find.text('Wordly AI'), findsOneWidget);
    expect(find.text('Çevrimiçi'), findsOneWidget);
    for (final title in [
      'Bir kelimenin anlamını sor',
      'Örnek cümle iste',
      'Telaffuz çalışalım',
      'Günlük konuşma pratiği yap',
      'Kendi cümleni kontrol et',
      'Kelimelerle ilgili oyunlar',
    ]) {
      expect(find.text(title), findsOneWidget);
    }
    if (const bool.fromEnvironment('EXPORT_CHAT_PREVIEW')) {
      await tester.runAsync(
        () => precacheImage(
          const AssetImage('assets/images/robot.png'),
          tester.element(find.byType(ChatScreen)),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('chat-design-preview')),
        );
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        await File(
          '.local-assistant/chat-design-preview.png',
        ).writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
    }
    await tester.ensureVisible(find.text('Bir kelimenin anlamını sor'));
    await tester.tap(find.text('Bir kelimenin anlamını sor'));
    await tester.pumpAndSettle();
    expect(requests, isEmpty);
    if (const bool.fromEnvironment('EXPORT_WORD_QUERY_PREVIEW')) {
      await tester.runAsync(
        () => precacheImage(
          const AssetImage('assets/images/word_query_robot.png'),
          tester.element(find.byKey(const ValueKey('word-query-dialog'))),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('chat-design-preview')),
        );
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        await File(
          '.local-assistant/word-query-preview.png',
        ).writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
    }
    await tester.ensureVisible(find.text('Anlamını sor'));
    await tester.tap(find.text('Anlamını sor'));
    await tester.pumpAndSettle();
    expect(
      find.text('Bir İngilizce kelime veya kısa ifade yaz.'),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const ValueKey('word-query-input')),
      'opportunity',
    );
    await tester.ensureVisible(find.text('Anlamını sor'));
    await tester.tap(find.text('Anlamını sor'));
    await tester.pumpAndSettle();
    expect(requests, hasLength(1));
    expect(requests.single['word'], 'opportunity');
    expect(
      (requests.single['messages'] as List).single['content'],
      '"opportunity" kelimesini açıklar mısın?',
    );
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('opportunity'), findsOneWidget);
    expect(find.text('Noun'), findsOneWidget);
    expect(find.text('fırsat'), findsOneWidget);
    expect(find.text('Bu senin için harika bir fırsat.'), findsOneWidget);
    if (const bool.fromEnvironment('EXPORT_CHAT_PREVIEW')) {
      await tester.runAsync(() async {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('chat-design-preview')),
        );
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        await File(
          '.local-assistant/word-definition-preview.png',
        ).writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
    }
    await tester.ensureVisible(find.byTooltip('Faydalı'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Faydalı'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('Cevabı kaydet'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Cevabı kaydet'));
    await tester.pumpAndSettle();
    final saved = chats.saved.values.single.values.single.messages.last;
    expect(saved.feedback, 'like');
    expect(saved.bookmarked, isTrue);
    final id = container.read(chatProvider).activeId!;
    container.read(chatProvider.notifier).clear();
    container.read(chatProvider.notifier).open(id);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Kaydı kaldır'), findsOneWidget);
    expect(
      container.read(chatProvider).messages.last.definition!.word,
      'opportunity',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Interrupted word requests retry as cards and fit large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final chats = MemoryChatRepository();
    chats.saved['fixture@wordly.test'] = {
      'word': ChatConversation(
        id: 'word',
        updatedAt: DateTime.now(),
        pending: true,
        messages: const [
          ChatMessage('user', 'Explain opportunity', wordQuery: 'opportunity'),
        ],
      ),
    };
    final definition = WordDefinition(
      word: 'opportunity',
      pronunciation: '/ˌɒpəˈtjuːnəti/',
      partOfSpeech: 'Noun',
      meaning: 'fırsat',
      examples: const [
        WordExample('Take the opportunity.', 'Fırsatı değerlendir.'),
        WordExample('This is an opportunity.', 'Bu bir fırsat.'),
      ],
    );
    final requests = <Map<String, dynamic>>[];
    final container = await mount(
      tester,
      MockClient((request) async {
        requests.add(jsonDecode(request.body) as Map<String, dynamic>);
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'reply': definition.plainText,
              'definition': definition.toJson(),
            }),
          ),
          200,
        );
      }),
      chats: chats,
    );
    await tester.tap(find.byKey(const ValueKey('open-chat')));
    await tester.pumpAndSettle();
    container.read(chatProvider.notifier).open('word');
    await tester.pumpAndSettle();
    await container.read(chatProvider.notifier).send();
    await tester.pumpAndSettle();
    expect(requests.single['word'], 'opportunity');
    expect(container.read(chatProvider).messages, hasLength(2));
    expect(
      container.read(chatProvider).messages.last.definition!.meaning,
      'fırsat',
    );
    expect(find.text('opportunity'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('Incomplete word cards fail with a retryable response error', () async {
    final service = ChatService(
      MockClient(
        (_) async =>
            http.Response('{"reply":"opportunity means a chance"}', 200),
      ),
    );
    await expectLater(
      service.reply(
        address: 'http://localhost:8765',
        level: 'A1',
        corrections: true,
        messages: const [
          ChatMessage('user', 'Explain opportunity', wordQuery: 'opportunity'),
        ],
      ),
      throwsA(isA<ChatFailure>().having((e) => e.code, 'code', 'response')),
    );
  });

  test(
    'Online indicator requires a ready model from the health endpoint',
    () async {
      for (final fixture in [
        (200, '{"status":"ready"}', true),
        (503, '{"status":"model_missing"}', false),
        (200, '{"reply":"Hello"}', false),
      ]) {
        final service = ChatService(
          MockClient((request) async {
            expect(request.method, 'GET');
            expect(request.url.path, '/health');
            return http.Response(fixture.$2, fixture.$1);
          }),
        );
        expect(await service.ready('http://127.0.0.1:8765'), fixture.$3);
      }
    },
  );

  test('Service rejects invalid addresses before sending messages', () {
    for (final address in [
      'localhost:8765',
      'file:///tmp/chat',
      'http://host/chat',
      'http://user:pass@host',
    ]) {
      expect(() => ChatService.endpoint(address), throwsA(isA<ChatFailure>()));
    }
  });
}
