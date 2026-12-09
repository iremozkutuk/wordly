import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/learning/presentation/learning_controller.dart';
import '../core/providers/current_day_provider.dart';
import '../core/services/platform_providers.dart';
import '../features/learning/domain/learning_state.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';
import 'splash/wordly_splash.dart';

class WordlyApp extends ConsumerStatefulWidget {
  const WordlyApp({super.key});
  @override
  ConsumerState<WordlyApp> createState() => _WordlyAppState();
}

class _WordlyAppState extends ConsumerState<WordlyApp>
    with WidgetsBindingObserver {
  String? _lastPayload;
  Future<void> _pendingSync = Future.value();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _lastPayload = null;
      final current = ref.read(learningProvider).asData?.value;
      if (current != null) {
        _sync(current);
      }
    }
  }

  Future<void> _sync(LearningState s) {
    _pendingSync = _pendingSync.then((_) async {
      if (mounted) {
        await _performSync(s);
      }
    });
    return _pendingSync;
  }

  Future<void> _performSync(LearningState s) async {
    final payload = '${s.level}:${s.onboarded}';
    if (payload == _lastPayload) {
      return;
    }
    _lastPayload = payload;
    final router = ref.read(routerProvider);
    try {
      final notifications = ref.read(notificationServiceProvider);
      await notifications.initialize((path) => router.go(path));
      await notifications.configure(s.settings);
    } catch (_) {
      if (mounted) {
        ref
            .read(integrationErrorProvider.notifier)
            .set(
              'Bildirimler hazırlanamadı. / Reminders could not be prepared.',
            );
      }
    }
    try {
      await ref.read(widgetServiceProvider).sync(s);
    } catch (_) {
      _lastPayload = null;
      if (mounted) {
        ref
            .read(integrationErrorProvider.notifier)
            .set(
              'Widget güncellenemedi. Uygulamayı yeniden açarak tekrar deneyin. / Could not update widget. Reopen the app to try again.',
            );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Keep the calendar running while the app is mounted, including on routes
    // that do not display a date. Listening does not rebuild the router tree.
    ref.listen(currentDayProvider, (_, _) {});
    ref.listen(learningProvider, (_, next) {
      final value = next.asData?.value;
      if (value != null) {
        _sync(value);
      }
    });
    final s = ref.watch(learningProvider).asData?.value;
    return MaterialApp.router(
      title: 'Wordly',
      debugShowCheckedModeBanner: false,
      builder: (context, child) =>
          WordlySplash(child: child ?? const SizedBox.shrink()),
      theme: AppTheme.make(Brightness.light),
      darkTheme: AppTheme.make(Brightness.dark),
      themeMode: s?.theme == 'light'
          ? ThemeMode.light
          : s?.theme == 'dark'
          ? ThemeMode.dark
          : ThemeMode.system,
      locale: Locale(s?.language ?? 'tr'),
      supportedLocales: const [Locale('tr'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
