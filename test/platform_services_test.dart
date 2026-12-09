import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:wordly/core/constants/app_constants.dart';
import 'package:wordly/core/errors/app_exception.dart';
import 'package:wordly/features/learning/domain/learning_state.dart';
import 'package:wordly/features/notifications/data/notification_service.dart';
import 'package:wordly/features/widget/data/widget_service.dart';
import 'package:wordly/features/words/domain/word.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const widgetChannel = MethodChannel('home_widget');
  const notificationChannel = MethodChannel(
    'dexterous.com/flutter/local_notifications',
  );
  const timezoneChannel = MethodChannel('flutter_timezone');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    IOSFlutterLocalNotificationsPlugin.registerWith();
  });
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(widgetChannel, null);
    messenger.setMockMethodCallHandler(notificationChannel, null);
    messenger.setMockMethodCallHandler(timezoneChannel, null);
  });
  test(
    'Widget publishes atomic level and catalog before reloading correct kind',
    () async {
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(widgetChannel, (call) async {
        calls.add(call);
        return true;
      });
      const word = Word(
        id: 'a1-000',
        english: 'apple',
        turkish: 'elma',
        pronunciation: '/apple/',
        example: 'An apple.',
        translation: 'Bir elma.',
        level: 'A1',
        category: 'Food',
      );
      await WidgetService().sync(
        const LearningState(
          words: [word],
          settings: {'level': 'A1'},
          favorites: {},
          learned: {},
        ),
      );
      expect(calls.map((c) => c.method), [
        'setAppGroupId',
        'saveWidgetData',
        'updateWidget',
      ]);
      expect(calls[0].arguments['groupId'], AppConstants.appGroup);
      expect(calls[1].arguments['id'], AppConstants.catalogKey);
      final payload = jsonDecode(calls[1].arguments['data'] as String) as Map;
      expect(payload['version'], 1);
      expect(payload['level'], 'A1');
      expect(payload['words'][0]['id'], 'a1-000');
      expect(calls[2].arguments['ios'], AppConstants.widgetKind);
    },
  );
  test('Notification permission denial never schedules a reminder', () async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(notificationChannel, (call) async {
      calls.add(call);
      if (call.method == 'initialize') {
        return true;
      }
      if (call.method == 'requestPermissions') {
        return false;
      }
      return null;
    });
    final service = NotificationService();
    await service.initialize((_) {});
    await expectLater(
      service.configure({'notifications': 'true'}, requestPermission: true),
      throwsA(isA<AppException>()),
    );
    expect(calls.where((c) => c.method == 'zonedSchedule'), isEmpty);
  });
  test(
    'Reminder repeats at chosen local time and disabling cancels it',
    () async {
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(notificationChannel, (call) async {
        calls.add(call);
        if (call.method == 'initialize' ||
            call.method == 'requestPermissions') {
          return true;
        }
        return null;
      });
      messenger.setMockMethodCallHandler(
        timezoneChannel,
        (_) async => 'Europe/Istanbul',
      );
      final service = NotificationService();
      await service.initialize((_) {});
      await service.configure({
        'notifications': 'true',
        'notificationTime': '21:17',
        'language': 'en',
      }, requestPermission: true);
      final scheduled =
          calls.singleWhere((c) => c.method == 'zonedSchedule').arguments
              as Map;
      expect(scheduled['timeZoneName'], 'Europe/Istanbul');
      expect(scheduled['scheduledDateTime'], contains('21:17:00'));
      expect(
        scheduled['matchDateTimeComponents'],
        DateTimeComponents.time.index,
      );
      expect(scheduled['payload'], '/');
      await service.configure({'notifications': 'false'});
      expect(calls.last.method, 'cancel');
    },
  );
}
