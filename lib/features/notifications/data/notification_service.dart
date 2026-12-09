import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../../../core/errors/app_exception.dart';

class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool get supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
  Future<void> initialize(void Function(String) onTap) async {
    if (!supported || _initialized) {
      return;
    }
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      const InitializationSettings(
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (_) => onTap('/'),
    );
    _initialized = true;
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      onTap('/');
    }
  }

  Future<void> configure(
    Map<String, String> settings, {
    bool requestPermission = false,
  }) async {
    if (!supported) {
      if (requestPermission) {
        throw const AppException(
          'Bildirimler iPhone üzerinde kullanılabilir. / Reminders are available on iPhone.',
        );
      }
      return;
    }
    if (!_initialized) {
      throw StateError('Notifications not initialized');
    }
    if (settings['notifications'] != 'true') {
      await _plugin.cancel(1);
      return;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (requestPermission &&
        await ios?.requestPermissions(alert: true, badge: true, sound: true) !=
            true) {
      throw const AppException(
        'Bildirim izni verilmedi. iPhone Ayarlar → Wordly → Bildirimler bölümünü kontrol edin. / Enable notifications in iPhone Settings.',
      );
    }
    tz.setLocalLocation(
      tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier),
    );
    final time = (settings['notificationTime'] ?? '09:00').split(':');
    final now = tz.TZDateTime.now(tz.local);
    var next = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      int.parse(time[0]),
      int.parse(time[1]),
    );
    if (!next.isAfter(now)) {
      next = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day + 1,
        int.parse(time[0]),
        int.parse(time[1]),
      );
    }
    final tr = settings['language'] != 'en';
    await _plugin.zonedSchedule(
      1,
      'Wordly',
      tr
          ? 'Günün kelimesi seni bekliyor. Birlikte öğrenelim!'
          : 'Your daily word is ready. Let’s learn!',
      next,
      const NotificationDetails(iOS: DarwinNotificationDetails()),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: '/',
    );
  }
}
