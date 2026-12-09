import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wordly/app/theme/text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/page_frame.dart';
import '../../learning/presentation/learning_controller.dart';
import '../../learning/presentation/learning_status_view.dart';
import 'widgets/word_library_card.dart';
import 'widgets/words_controls.dart';
import 'widgets/words_header.dart';
import 'widgets/words_surface.dart';

enum _WordOrder { catalog, alphabetical, reverse }

class WordsScreen extends ConsumerStatefulWidget {
  const WordsScreen({super.key});
  @override
  ConsumerState<WordsScreen> createState() => _WordsScreenState();
}

class _WordsScreenState extends ConsumerState<WordsScreen> {
  String query = '', level = '', category = '', collection = 'all';
  bool _showFilters = true;
  _WordOrder _order = _WordOrder.alphabetical;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final learning = ref.watch(learningProvider);
    final s = learning.asData?.value;
    if (s == null) return LearningStatusView(state: learning);
    final categories = s.words.map((w) => w.category).toSet().toList()..sort();
    final search = query.trim().toLowerCase();
    final words = s.words
        .where(
          (w) =>
              (level.isEmpty || w.level == level) &&
              (category.isEmpty || w.category == category) &&
              (collection != 'favorites' || s.favorites.contains(w.id)) &&
              (collection != 'learned' || s.learned.containsKey(w.id)) &&
              '${w.english} ${w.turkish}'.toLowerCase().contains(search),
        )
        .toList();
    if (_order != _WordOrder.catalog) {
      words.sort(
        (a, b) => _order == _WordOrder.alphabetical
            ? a.english.toLowerCase().compareTo(b.english.toLowerCase())
            : b.english.toLowerCase().compareTo(a.english.toLowerCase()),
      );
    }
    String orderLabel(_WordOrder order) => switch (order) {
      _WordOrder.catalog => s.text('Varsayılan', 'Default'),
      _WordOrder.alphabetical => s.text('A’dan Z’ye', 'A to Z'),
      _WordOrder.reverse => s.text('Z’den A’ya', 'Z to A'),
    };
    final filters = [
      WordFilterField(
        label: s.text('Seviye', 'Level'),
        value: level,
        icon: Icons.bar_chart_rounded,
        items: [
          DropdownMenuItem(
            value: '',
            child: Text(
              s.text('Tüm seviyeler', 'All levels'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          ...AppConstants.levels.map(
            (l) => DropdownMenuItem(value: l, child: Text(l)),
          ),
        ],
        onChanged: (value) => setState(() => level = value ?? ''),
      ),
      WordFilterField(
        label: s.text('Kategori', 'Category'),
        value: category,
        icon: Icons.layers_outlined,
        items: [
          DropdownMenuItem(
            value: '',
            child: Text(
              s.text('Tümü', 'All'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          ...categories.map(
            (c) => DropdownMenuItem(
              value: c,
              child: Text(
                s.categoryLabel(c),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
        onChanged: (value) => setState(() => category = value ?? ''),
      ),
    ];
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: WordsBackground(
        child: SafeArea(
          bottom: false,
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
                sliver: SliverList.list(
                  children: [
                    WordsHeader(learning: s),
                    const SizedBox(height: 8),
                    WordPracticeCard(
                      learning: s,
                      count: words.length,
                      onTap: words.isEmpty
                          ? null
                          : () => context.push(
                              Uri(
                                path: '/practice',
                                queryParameters: {
                                  'ids': words.map((w) => w.id).join(','),
                                },
                              ).toString(),
                            ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: LibrarySurface(
                            radius: 25,
                            child: TextField(
                              controller: _searchController,
                              style: const TextStyle(
                                color: WordsPalette.ink,
                                fontSize: 13,
                              ),
                              cursorColor: WordsPalette.violet,
                              decoration: InputDecoration(
                                hintText: s.text(
                                  'Kelime veya anlam ara...',
                                  'Search word or meaning...',
                                ),
                                hintStyle: const TextStyle(
                                  color: WordsPalette.muted,
                                  fontSize: 13,
                                ),
                                prefixIcon: const Icon(
                                  Icons.search_rounded,
                                  color: WordsPalette.ink,
                                  size: 24,
                                ),
                                filled: false,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                  horizontal: 8,
                                ),
                              ),
                              onChanged: (value) =>
                                  setState(() => query = value),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        LibrarySurface(
                          radius: 30,
                          child: IconButton(
                            tooltip: s.text(
                              'Filtreleri göster / gizle',
                              'Show / hide filters',
                            ),
                            color: WordsPalette.ink,
                            onPressed: () =>
                                setState(() => _showFilters = !_showFilters),
                            icon: const Icon(Icons.tune_rounded),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 13),
                    WordCollections(
                      learning: s,
                      value: collection,
                      onChanged: (value) => setState(() => collection = value),
                    ),
                    if (_showFilters) ...[
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final minimumWidth =
                              150 *
                              MediaQuery.textScalerOf(context).scale(16) /
                              16;
                          if (constraints.maxWidth < minimumWidth * 2 + 12) {
                            return Column(
                              children: [
                                filters[0],
                                const SizedBox(height: 10),
                                filters[1],
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(child: filters[0]),
                              const SizedBox(width: 12),
                              Expanded(child: filters[1]),
                            ],
                          );
                        },
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            s.text(
                              '${words.length} kelime',
                              '${words.length} words',
                            ),
                            style: TextStyle(
                              color: WordsPalette.ink,
                              fontSize: 13,
                              fontFamily: AppTextStyles.pageTitle.fontFamily,
                            ),
                          ),
                        ),
                        PopupMenuButton<_WordOrder>(
                          tooltip: s.text('Sıralama', 'Sort'),
                          initialValue: _order,
                          onSelected: (value) => setState(() => _order = value),
                          itemBuilder: (_) => _WordOrder.values
                              .map(
                                (value) => PopupMenuItem(
                                  value: value,
                                  child: Text(orderLabel(value)),
                                ),
                              )
                              .toList(),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.swap_vert_rounded,
                                  color: WordsPalette.ink,
                                  size: 22,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  orderLabel(_order),
                                  style: const TextStyle(
                                    color: WordsPalette.ink,
                                    fontSize: 11,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: WordsPalette.ink,
                                  size: 19,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (words.isEmpty)
                      LibrarySurface(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.manage_search_rounded,
                                color: WordsPalette.violet,
                                size: 34,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                s.text(
                                  'Henüz burada bir kelime yok. Filtreleri değiştirmeyi dene.',
                                  'No words here yet. Try changing your filters.',
                                ),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: WordsPalette.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  22,
                  0,
                  22,
                  24 + MediaQuery.paddingOf(context).bottom,
                ),
                sliver: SliverList.separated(
                  itemCount: words.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 7),
                  itemBuilder: (context, index) {
                    final word = words[index];
                    return WordLibraryCard(
                      word: word,
                      colorIndex: index,
                      learned: s.learned.containsKey(word.id),
                      favorite: s.favorites.contains(word.id),
                      favoriteTooltip: s.text('Favori', 'Favorite'),
                      onFavorite: () => runAction(
                        context,
                        () => ref
                            .read(learningProvider.notifier)
                            .favorite(word.id),
                      ),
                      onTap: () => context.push('/word/${word.id}'),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
