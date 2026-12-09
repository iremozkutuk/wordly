import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Kept injectable so midnight and resume behavior can be tested without waiting.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final currentDayProvider = NotifierProvider<CurrentDay, DateTime>(
  CurrentDay.new,
);

/// Publishes only calendar-day changes; never replaces the navigation tree.
class CurrentDay extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = ref.watch(clockProvider);
    Timer? timer;
    var active = true;

    DateTime day(DateTime time) => DateTime(time.year, time.month, time.day);

    void schedule() {
      timer?.cancel();
      if (!active) {
        return;
      }
      final time = now();
      timer = Timer(
        DateTime(time.year, time.month, time.day + 1).difference(time) +
            const Duration(seconds: 1),
        () {
          final today = day(now());
          if (state != today) {
            state = today;
          }
          schedule();
        },
      );
    }

    void refresh() {
      final today = day(now());
      if (state != today) {
        state = today;
      }
      schedule();
    }

    final lifecycle = AppLifecycleListener(onResume: refresh);
    ref.onCancel(() {
      active = false;
      timer?.cancel();
    });
    ref.onResume(() {
      active = true;
      // A subscription can resume during widget build; publish after it finishes.
      timer = Timer(Duration.zero, refresh);
    });
    ref.onDispose(() {
      timer?.cancel();
      lifecycle.dispose();
    });
    schedule();
    return day(now());
  }
}
