import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/learning/presentation/learning_controller.dart';

/// A recoverable destination for malformed or unknown deep links.
class NavigationErrorScreen extends ConsumerWidget {
  const NavigationErrorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(
      learningProvider.select((state) => state.asData?.value.language),
    );
    final english = language == 'en';
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                english ? 'Page not found.' : 'Sayfa bulunamadı.',
                textAlign: TextAlign.center,
              ),
              TextButton(
                onPressed: () => context.go('/'),
                child: Text(english ? 'Go to home' : 'Ana sayfaya dön'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
