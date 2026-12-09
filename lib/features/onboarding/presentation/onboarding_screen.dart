import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../learning/presentation/learning_status_view.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/page_frame.dart';
import '../../learning/presentation/learning_controller.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int page = 0;
  String level = 'A1';
  bool saving = false;
  @override
  Widget build(BuildContext context) {
    final learningState = ref.watch(learningProvider);
    final s = learningState.asData?.value;
    if (s == null) {
      return LearningStatusView(state: learningState);
    }
    final titles = [
      s.text('Her gün bir kelime.', 'One word, every day.'),
      s.text('İngilizce, bir bakış uzağında.', 'English, just a glance away.'),
      s.text('Senin hızında öğren.', 'Learn at your own pace.'),
    ];
    final descriptions = [
      s.text(
        'Küçük bir alışkanlıkla kelime dünyanı büyüt. İnternet bağlantısına ihtiyacın yok.',
        'Build your vocabulary with a small daily habit. Available offline.',
      ),
      s.text(
        'Günün kelimesini Türkçe anlamıyla kilit ekranında gör. Widget’ı kurulum rehberiyle ekleyebilirsin.',
        'See today’s word and its Turkish meaning on your Lock Screen. Add the widget using our setup guide.',
      ),
      s.text(
        'Başlangıç seviyeni seç. İstediğin zaman ayarlardan değiştirebilirsin.',
        'Choose your level. You can change it anytime in Settings.',
      ),
    ];
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Text(
                    'wordly',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => runAction(
                      context,
                      () => ref
                          .read(learningProvider.notifier)
                          .setting(
                            'language',
                            s.language == 'tr' ? 'en' : 'tr',
                          ),
                    ),
                    child: Text(s.language == 'tr' ? 'EN' : 'TR'),
                  ),
                ],
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    child: Column(
                      key: ValueKey(page),
                      children: [
                        const SizedBox(height: 60),
                        Icon(
                          [
                            Icons.auto_awesome_rounded,
                            Icons.lock_outline_rounded,
                            Icons.spa_outlined,
                          ][page],
                          size: 100,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 40),
                        Text(
                          titles[page],
                          style: Theme.of(context).textTheme.headlineLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          descriptions[page],
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 17, height: 1.6),
                        ),
                        if (page == 2) ...[
                          const SizedBox(height: 28),
                          Wrap(
                            spacing: 8,
                            children: AppConstants.levels
                                .map(
                                  (v) => ChoiceChip(
                                    label: Text(v),
                                    selected: level == v,
                                    onSelected: (_) =>
                                        setState(() => level = v),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  3,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    height: 6,
                    width: i == page ? 28 : 6,
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: i == page
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: saving
                    ? null
                    : () async {
                        if (page < 2) {
                          setState(() => page++);
                          return;
                        }
                        setState(() => saving = true);
                        await runAction(context, () async {
                          final c = ref.read(learningProvider.notifier);
                          await c.setting('level', level);
                          await c.setting('onboarded', 'true');
                        });
                        if (mounted) {
                          setState(() => saving = false);
                        }
                      },
                child: Text(
                  saving
                      ? s.text('Kaydediliyor…', 'Saving…')
                      : page == 2
                      ? s.text('Başlayalım', 'Let’s begin')
                      : s.text('Devam et', 'Continue'),
                ),
              ),
              if (page > 0)
                TextButton(
                  onPressed: saving ? null : () => setState(() => page--),
                  child: Text(s.text('Geri', 'Back')),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
