import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../learning/presentation/learning_controller.dart';
import '../../learning/presentation/learning_status_view.dart';

class WidgetGuideScreen extends ConsumerWidget {
  const WidgetGuideScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final learningState = ref.watch(learningProvider);
    final learning = learningState.asData?.value;
    if (learning == null) {
      return LearningStatusView(state: learningState);
    }

    final text = learning.text;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final background = dark ? const Color(0xFF201A30) : const Color(0xFFF6F2FF);
    final surface = dark ? const Color(0xFF302641) : Colors.white;
    final ink = dark ? const Color(0xFFF8F2FF) : const Color(0xFF251A43);
    final muted = dark ? const Color(0xFFCDC0DF) : const Color(0xFF675A7E);
    final accent = dark ? const Color(0xFFD6BFFF) : const Color(0xFF6030B1);
    final tint = dark ? const Color(0xFF43345D) : const Color(0xFFEFE5FF);
    final border = dark ? const Color(0xFF4F4164) : const Color(0xFFE8DFF7);

    final steps = [
      (
        title: text('Wordly’yi aç', 'Open Wordly'),
        detail: text(
          'Uygulamayı en az bir kez aç ve İngilizce seviyeni seç.',
          'Open the app at least once and choose your English level.',
        ),
      ),
      (
        title: text('Kilit ekranını düzenle', 'Edit your Lock Screen'),
        detail: text(
          'Kilit ekranına uzun bas. Özelleştir’e, ardından Kilit Ekranı’na dokun.',
          'Touch and hold the Lock Screen. Tap Customize, then Lock Screen.',
        ),
      ),
      (
        title: text('Wordly’yi bul', 'Find Wordly'),
        detail: text(
          'Saatin altındaki widget alanına dokun ve listeden Wordly’yi seç.',
          'Tap the widget area below the clock and choose Wordly from the list.',
        ),
      ),
      (
        title: text('Widget’ı ekle', 'Add the widget'),
        detail: text(
          'Dikdörtgen Wordly widget’ını ekle ve Bitti’ye dokun.',
          'Add the rectangular Wordly widget and tap Done.',
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: ink,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        toolbarHeight: 60,
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Center(
            child: BackButton(
              style: IconButton.styleFrom(
                backgroundColor: tint,
                foregroundColor: accent,
                minimumSize: const Size.square(48),
              ),
            ),
          ),
        ),
        titleSpacing: 6,
        title: Text(
          text('Widget rehberi', 'Widget guide'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: ink,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                20,
                8,
                20,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                _GuidePreview(
                  title: text('Bir bakışta Wordly', 'Wordly at a glance'),
                  compatibility: text(
                    'iOS 16 ve üzeri · Kilit ekranı',
                    'iOS 16 and later · Lock Screen',
                  ),
                  exampleLabel: text('Örnek widget', 'Example widget'),
                ),
                const SizedBox(height: 24),
                Semantics(
                  header: true,
                  child: Text(
                    text('Kurulum adımları', 'Setup steps'),
                    style: TextStyle(
                      color: ink,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    children: [
                      for (final (index, step) in steps.indexed) ...[
                        if (index > 0)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Divider(color: border, height: 1),
                          ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              constraints: const BoxConstraints(
                                minWidth: 36,
                                minHeight: 36,
                              ),
                              padding: const EdgeInsets.all(6),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: tint,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${index + 1}',
                                style: TextStyle(
                                  color: accent,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    step.title,
                                    style: TextStyle(
                                      color: ink,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    step.detail,
                                    style: TextStyle(
                                      color: muted,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: tint,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline_rounded, color: accent, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          text(
                            'Widget, Wordly kapalıyken de günün kelimesini gösterir. Güncelleme saatini iOS belirler. Kelime ayrıntısını görmek için widget’a dokun.',
                            'The widget shows the daily word even when Wordly is closed. iOS decides when it updates. Tap the widget to see the word details.',
                          ),
                          style: TextStyle(
                            color: ink,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GuidePreview extends StatelessWidget {
  const _GuidePreview({
    required this.title,
    required this.compatibility,
    required this.exampleLabel,
  });

  final String title;
  final String compatibility;
  final String exampleLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF392363), Color(0xFF623BA5)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 27,
                height: 1.15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            compatibility,
            style: const TextStyle(color: Color(0xFFF2E7FF), fontSize: 13),
          ),
          const SizedBox(height: 17),
          Semantics(
            label: exampleLabel,
            container: true,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF281A46).withValues(alpha: .6),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF9A79C9)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 12,
                        color: Color(0xFFE4D1FF),
                      ),
                      SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'WORDLY',
                          style: TextStyle(
                            color: Color(0xFFE4D1FF),
                            fontSize: 10,
                            letterSpacing: 1,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 3),
                  Text(
                    'book',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'kitap',
                    style: TextStyle(color: Color(0xFFF2E7FF), fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
