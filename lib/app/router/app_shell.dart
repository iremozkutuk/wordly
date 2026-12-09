import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/platform_providers.dart';
import '../../features/learning/presentation/learning_controller.dart';
import '../../features/learning/presentation/learning_status_view.dart';
import '../theme/app_colors.dart';
import 'app_bottom_nav_bar.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final learning = ref.watch(learningProvider);
    final value = learning.asData?.value;
    if (value == null) {
      return LearningStatusView(state: learning);
    }
    final integrationError = ref.watch(integrationErrorProvider);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value:
          navigationShell.currentIndex == 0 ||
              Theme.of(context).brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        extendBody: true,
        resizeToAvoidBottomInset: navigationShell.currentIndex != 4,
        backgroundColor: navigationShell.currentIndex == 0
            ? HomePalette.lavender
            : null,
        body: Column(
          children: [
            if (integrationError != null)
              SafeArea(
                bottom: false,
                child: MaterialBanner(
                  content: Text(integrationError),
                  actions: [
                    TextButton(
                      onPressed: () =>
                          ref.read(integrationErrorProvider.notifier).set(null),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              ),
            Expanded(child: navigationShell),
          ],
        ),
        bottomNavigationBar: AppBottomNavBar(
          currentIndex: navigationShell.currentIndex,
          learning: value,
          onChatPressed: () {
            FocusManager.instance.primaryFocus?.unfocus();
            navigationShell.goBranch(4);
          },
          onDestinationSelected: (index) {
            FocusManager.instance.primaryFocus?.unfocus();
            navigationShell.goBranch(index);
          },
        ),
      ),
    );
  }
}
