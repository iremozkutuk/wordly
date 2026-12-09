import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wordly/app/theme/text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/page_frame.dart';
import '../../learning/presentation/learning_controller.dart';
import '../../learning/presentation/learning_status_view.dart';
import 'widgets/settings_widgets.dart';
import '../../auth/presentation/auth_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(learningProvider);
    final s = state.asData?.value;
    if (s == null) return LearningStatusView(state: state);
    final controller = ref.read(learningProvider.notifier);
    void setting(String key, String? value) {
      if (value != null) {
        runAction(context, () => controller.setting(key, value));
      }
    }

    final timeLabel = s.settings['notificationTime'] ?? '09:00';
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: SettingsBackground(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              22,
              6,
              22,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              SettingsHeader(
                title: s.text('Ayarlar', 'Settings'),
                subtitle: s.text(
                  'Öğrenme ritmini kendin belirle.',
                  'Make learning your own.',
                ),
              ),
              const SizedBox(height: 10),
              SettingsFieldCard(
                key: const ValueKey('settings-level'),
                icon: Icons.menu_book_outlined,
                label: s.text('İngilizce seviyen', 'English level'),
                value: s.level,
                items: AppConstants.levels
                    .map(
                      (level) =>
                          DropdownMenuItem(value: level, child: Text(level)),
                    )
                    .toList(),
                onChanged: (value) => setting('level', value),
              ),
              const SizedBox(height: 14),
              SettingsFieldCard(
                key: const ValueKey('settings-theme'),
                icon: Icons.desktop_windows_outlined,
                blue: true,
                label: s.text('Görünüm', 'Appearance'),
                value: s.theme,
                items: [
                  DropdownMenuItem(
                    value: 'system',
                    child: Text(s.text('Sistem', 'System')),
                  ),
                  DropdownMenuItem(
                    value: 'light',
                    child: Text(s.text('Açık', 'Light')),
                  ),
                  DropdownMenuItem(
                    value: 'dark',
                    child: Text(s.text('Koyu', 'Dark')),
                  ),
                ],
                onChanged: (value) => setting('theme', value),
              ),
              const SizedBox(height: 14),
              SettingsFieldCard(
                key: const ValueKey('settings-language'),
                icon: Icons.language_rounded,
                label: s.text('Uygulama dili', 'App language'),
                value: s.language,
                items: const [
                  DropdownMenuItem(value: 'tr', child: Text('Türkçe')),
                  DropdownMenuItem(value: 'en', child: Text('English')),
                ],
                onChanged: (value) => setting('language', value),
              ),
              const SizedBox(height: 18),
              SettingsReminderCard(
                enabled: s.settings['notifications'] == 'true',
                title: s.text('Günlük hatırlatıcı', 'Daily reminder'),
                subtitle: s.text(
                  'Her gün öğrenmeye zaman ayır.',
                  'A little time to learn, every day.',
                ),
                timeTitle: s.text('Bildirim saati', 'Reminder time'),
                time: timeLabel,
                onChanged: (value) => setting('notifications', '$value'),
                onTime: () async {
                  final parts = timeLabel.split(':');
                  final time = await showTimePicker(
                    context: context,
                    initialEntryMode:
                        MediaQuery.sizeOf(context).width < 360 &&
                            MediaQuery.textScalerOf(context).scale(16) > 23
                        ? TimePickerEntryMode.inputOnly
                        : TimePickerEntryMode.dial,
                    builder: (context, child) {
                      final actions = TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      );
                      return MediaQuery(
                        data: MediaQuery.of(
                          context,
                        ).copyWith(alwaysUse24HourFormat: true),
                        child: Theme(
                          data: Theme.of(context).copyWith(
                            timePickerTheme: TimePickerTheme.of(context)
                                .copyWith(
                                  cancelButtonStyle: actions,
                                  confirmButtonStyle: actions,
                                ),
                          ),
                          child: child!,
                        ),
                      );
                    },
                    initialTime: TimeOfDay(
                      hour: int.parse(parts[0]),
                      minute: int.parse(parts[1]),
                    ),
                  );
                  if (time != null && context.mounted) {
                    await runAction(
                      context,
                      () => controller.setting(
                        'notificationTime',
                        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 18),
              SettingsGuideCard(
                title: s.text('Kilit ekranı widget’ı', 'Lock Screen widget'),
                subtitle: s.text(
                  'Adım adım kurulum rehberi',
                  'Step-by-step setup guide',
                ),
                onTap: () => context.push('/widget-guide'),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                key: const ValueKey('settings-sign-out'),
                onPressed: () async {
                  final auth = ref.read(authControllerProvider.notifier);
                  await runAction(context, () async {
                    await auth.signOut();
                    if (context.mounted) context.go('/');
                  });
                },
                icon: const Icon(Icons.logout_rounded),
                label: Text(s.text('Çıkış yap', 'Sign out')),
              ),
              const SizedBox(height: 12),
               Text(
                'Wordly · 1.0.0',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: SettingsPalette.muted,
                  fontSize: 11,
                  fontFamily: AppTextStyles.pageTitle.fontFamily,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
