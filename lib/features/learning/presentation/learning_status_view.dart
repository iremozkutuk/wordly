import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../words/presentation/providers/word_catalog_providers.dart';
import 'learning_controller.dart';

/// Shared loading/error boundary for screens that depend on learning data.
class LearningStatusView extends ConsumerWidget {
  const LearningStatusView({super.key, required this.state});

  final AsyncValue<Object?> state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!state.hasError) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${state.error}', textAlign: TextAlign.center),
              TextButton(
                onPressed: () {
                  ref.invalidate(wordsProvider);
                  ref.invalidate(learningRepositoryProvider);
                  ref.invalidate(learningProvider);
                },
                child: const Text('Tekrar dene / Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
