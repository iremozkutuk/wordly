import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wordly/app/theme/text_styles.dart';
import '../../../core/widgets/page_frame.dart';
import '../../home/presentation/home_screen.dart'
    show pronunciationServiceProvider;
import '../../learning/presentation/learning_controller.dart';
import '../../learning/presentation/learning_status_view.dart';
import 'widgets/word_detail_surface.dart';
import 'widgets/words_surface.dart';

class WordDetailScreen extends ConsumerStatefulWidget {
  const WordDetailScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<WordDetailScreen> createState() => _WordDetailScreenState();
}

class _WordDetailScreenState extends ConsumerState<WordDetailScreen> {
  bool _busy = false;

  Future<void> _save(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    await runAction(context, action);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(learningProvider);
    final learning = state.asData?.value;
    if (learning == null) return LearningStatusView(state: state);
    final text = learning.text;
    final word = learning.words.where((w) => w.id == widget.id).firstOrNull;
    final learned = learning.learned.containsKey(widget.id);
    final favorite = learning.favorites.contains(widget.id);
    void toggleFavorite() =>
        _save(() => ref.read(learningProvider.notifier).favorite(widget.id));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F6FF),
        body: WordDetailBackground(
          child: SafeArea(
            bottom: false,
            child: ListView(
              key: ValueKey('word-detail-${widget.id}'),
              padding: EdgeInsets.fromLTRB(
                22,
                7,
                22,
                28 + MediaQuery.viewPaddingOf(context).bottom,
              ),
              children: [
                Row(
                  children: [
                    DetailIconButton(
                      tooltip: text('Geri', 'Back'),
                      icon: Icons.chevron_left_rounded,
                      onPressed: () => context.canPop()
                          ? context.pop()
                          : context.go('/words'),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Text(
                        text('Kelime detayı', 'Word details'),
                        style: TextStyle(
                          color: WordsPalette.ink,
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -.8,
                          fontFamily: AppTextStyles.pageTitle.fontFamily,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (word != null)
                      DetailIconButton(
                        key: const ValueKey('detail-favorite-header'),
                        tooltip: text('Favori', 'Favorite'),
                        icon: favorite
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        selected: favorite,
                        onPressed: _busy ? null : toggleFavorite,
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                if (word == null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 80),
                    child: Text(
                      text('Kelime bulunamadı.', 'Word not found.'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: WordsPalette.ink,
                        fontFamily: AppTextStyles.pageTitle.fontFamily,
                      ),
                    ),
                  )
                else ...[
                  DetailWordHero(
                    word: word,
                    speakTooltip: text(
                      'Telaffuzu dinle',
                      'Listen to pronunciation',
                    ),
                    onSpeak: () => runAction(
                      context,
                      () => ref
                          .read(pronunciationServiceProvider)
                          .speak(word.english),
                    ),
                  ),
                  const SizedBox(height: 18),
                  DetailInfoPanel(
                    title: text('Anlamı', 'Meaning'),
                    icon: Icons.menu_book_outlined,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 20,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F0FE).withValues(alpha: .9),
                        borderRadius: BorderRadius.circular(19),
                      ),
                      child: Text(
                        word.turkish,
                        style: const TextStyle(
                          color: WordsPalette.ink,
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DetailInfoPanel(
                    title: text('Türü', 'Category'),
                    icon: Icons.description_outlined,
                    blue: true,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3EAFE),
                          border: Border.all(color: const Color(0xFFDDC5FF)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          learning.categoryLabel(word.category),
                          style: TextStyle(
                            color: Color(0xFF7040C3),
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            fontFamily: AppTextStyles.pageTitle.fontFamily,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DetailActionButton(
                    key: const ValueKey('detail-learn'),
                    primary: true,
                    icon: Icons.check_rounded,
                    label: _busy
                        ? text('Kaydediliyor…', 'Saving…')
                        : learned
                        ? text('Öğrenildi', 'Learned')
                        : text('Öğrendim', 'I learned it'),
                    onPressed: _busy || learned
                        ? null
                        : () => _save(
                            () => ref
                                .read(learningProvider.notifier)
                                .learn(word.id),
                          ),
                  ),
                  const SizedBox(height: 16),
                  DetailActionButton(
                    key: const ValueKey('detail-favorite'),
                    primary: false,
                    icon: favorite
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    label: text('Favori', 'Favorite'),
                    onPressed: _busy ? null : toggleFavorite,
                  ),
                  if (word.example.isNotEmpty ||
                      word.translation.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    DetailInfoPanel(
                      title: text('Örnek cümle', 'Example sentence'),
                      icon: Icons.format_quote_rounded,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (word.example.isNotEmpty)
                            Text(
                              word.example,
                              style: TextStyle(
                                color: WordsPalette.ink,
                                fontSize: 16,
                                height: 1.5,
                                fontFamily: AppTextStyles.pageTitle.fontFamily,
                              ),
                            ),
                          if (word.example.isNotEmpty &&
                              word.translation.isNotEmpty)
                            const SizedBox(height: 8),
                          if (word.translation.isNotEmpty)
                            Text(
                              word.translation,
                              style: TextStyle(
                                color: WordsPalette.muted,
                                fontSize: 14,
                                height: 1.5,
                                fontFamily: AppTextStyles.pageTitle.fontFamily,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
