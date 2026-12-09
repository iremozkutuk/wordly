import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/learning/presentation/learning_controller.dart';
import '../../features/learning/presentation/learning_status_view.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/login_screen.dart';

/// Controls access to initialized routes without resetting their widget state.
class StartupGate extends ConsumerWidget {
  const StartupGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final account = auth.asData?.value;
    if (account == null) {
      return Scaffold(
        body: Center(
          child: auth.hasError
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Hesap bilgileri açılamadı. / Could not open account.',
                    ),
                    TextButton(
                      onPressed: () => ref.invalidate(authControllerProvider),
                      child: const Text('Tekrar dene / Retry'),
                    ),
                  ],
                )
              : const CircularProgressIndicator(),
        ),
      );
    }
    if (!account.authenticated && !account.isGuest) {
      final controller = ref.read(authControllerProvider.notifier);
      return PopScope(
        canPop: false,
        child: LoginScreen(
          onSubmit: controller.submit,
          onReset: controller.resetPassword,
          onRecoverySaved: controller.confirmRecoverySaved,
          onContinueAsGuest: () {
            context.go('/');
            controller.continueAsGuest();
          },
        ),
      );
    }
    final learning = ref.watch(learningProvider);
    final value = learning.asData?.value;
    if (value == null) {
      return LearningStatusView(state: learning);
    }
    return value.onboarded || account.isGuest
        ? child
        : const OnboardingScreen();
  }
}
