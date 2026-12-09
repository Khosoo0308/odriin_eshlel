import 'package:flutter/material.dart';

import '../data/quotes.dart';
import '../services/store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'card_studio_screen.dart';
import 'mood_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.store,
    required this.active,
    required this.onClose,
  });

  final Store store;
  final bool active;
  final VoidCallback onClose;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static final _wordSeparators = RegExp(r'[\s–—-]+');
  static final _featuredAuthors = quotes.map((q) => q.author).toSet().take(4);
  static const _topicColors = [
    accent,
    Color(0xFFB0BED9),
    Color(0xFF38E2F0),
    Color(0xFFC146F6),
    Color(0xFFFF465F),
    Color(0xFFE7F54A),
  ];

  final _search = TextEditingController();
  final _scroll = ScrollController();
  bool _savedOnly = false;
  String? _category;
  String? _author;

  Iterable<String> get _words => _search.text
      .toLowerCase()
      .split(_wordSeparators)
      .where((word) => word.isNotEmpty);

  bool get _hasFilters =>
      _words.isNotEmpty || _savedOnly || _category != null || _author != null;

  void _goBack() {
    if (!_hasFilters) {
      widget.onClose();
      return;
    }

    FocusScope.of(context).unfocus();
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() {
      _search.clear();
      _savedOnly = false;
      _category = null;
      _author = null;
    });
  }

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !widget.active,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && widget.active) _goBack();
        },
        child: _buildSearch(context),
      );

  Widget _buildSearch(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final words = _words;
    final saved = widget.store.saved;
    final results = quotes.where((quote) {
      final searchable = '${quote.text} ${quote.author}'.toLowerCase();
      return (!_savedOnly || saved.containsKey(quote.id)) &&
          (_category == null || quote.category == _category) &&
          (_author == null || quote.author == _author) &&
          words.every(searchable.contains);
    });

    return ListView(
      controller: _scroll,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Буцах',
              onPressed: _goBack,
              style: IconButton.styleFrom(
                backgroundColor: colors.surfaceContainerHighest,
                minimumSize: const Size.square(50),
              ),
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Эшлэл, зохиогч, сэдэв',
                      style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 6),
                  Text('Хайх', style: theme.textTheme.headlineLarge),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Эшлэл, зохиогч хайх',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Хайлтыг арилгах',
                    onPressed: () => setState(_search.clear),
                    icon: const Icon(Icons.close),
                  ),
            filled: true,
            fillColor: colors.surfaceContainerHighest,
            contentPadding:
                const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(36),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            FilterChip(
              label: const Text('Зөвхөн хадгалсан'),
              avatar: Icon(_savedOnly ? Icons.bookmark : Icons.bookmark_border),
              showCheckmark: false,
              selected: _savedOnly,
              selectedColor: colors.primaryContainer,
              onSelected: (selected) => setState(() => _savedOnly = selected),
            ),
            if (_category case final category?)
              InputChip(
                  label: Text(category),
                  onDeleted: () => setState(() => _category = null)),
            if (_author case final author?)
              InputChip(
                  label: Text(author),
                  onDeleted: () => setState(() => _author = null)),
          ],
        ),
        const SizedBox(height: 16),
        if (!_hasFilters) ...[
          Text('Ангилал', style: theme.textTheme.titleLarge),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth < 300 ? 1 : 2;
              final tileWidth =
                  (constraints.maxWidth - (columns - 1) * 12) / columns;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final (index, category) in categories.indexed)
                    SizedBox(
                      width: tileWidth,
                      child: _TopicTile(
                        label: category,
                        color: _topicColors[index],
                        onTap: () => setState(() => _category = category),
                      ),
                    ),
                  SizedBox(
                    width: tileWidth,
                    child: _TopicTile(
                      label: 'Сэтгэл санаа',
                      color: _topicColors.last,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => MoodScreen(store: widget.store)),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 22),
          Text('Зохиогч, эх сурвалж', style: theme.textTheme.titleLarge),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            children: [
              for (final author in _featuredAuthors)
                _AuthorTile(
                    author: author,
                    onTap: () => setState(() => _author = author)),
            ],
          ),
        ] else ...[
          Text('Хайлтын үр дүн', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          if (results.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Text(
                _savedOnly
                    ? 'Тохирох хадгалсан эшлэл олдсонгүй.'
                    : 'Тохирох эшлэл олдсонгүй.',
                textAlign: TextAlign.center,
              ),
            ),
          for (final quote in results)
            Panel(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: ListTile(
                title: Text(quote.text,
                    style: TextStyle(fontSize: 18 * widget.store.textScale)),
                subtitle: Text(quote.author),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CardStudioScreen(
                        quote: quote, textScale: widget.store.textScale),
                  ),
                ),
                trailing: IconButton(
                  tooltip: saved.containsKey(quote.id)
                      ? 'Хадгалснаас хасах'
                      : 'Хадгалах',
                  onPressed: () => widget.store.toggleSaved(quote),
                  icon: Icon(saved.containsKey(quote.id)
                      ? Icons.bookmark
                      : Icons.bookmark_border),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _TopicTile extends StatelessWidget {
  const _TopicTile(
      {required this.label, required this.color, required this.onTap});

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerHighest,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: navy,
                child: Icon(Icons.star_rounded, size: 30, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(label,
                      style: const TextStyle(fontWeight: FontWeight.bold))),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthorTile extends StatelessWidget {
  const _AuthorTile({required this.author, required this.onTap});

  final String author;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 76,
        child: Column(
          children: [
            Container(
              width: 66,
              height: 66,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.surfaceContainerHighest,
                border: Border.all(color: accent, width: 2),
              ),
              child: Text(author[0].toUpperCase(),
                  style: Theme.of(context).textTheme.headlineMedium),
            ),
            const SizedBox(height: 6),
            Text(author,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}
