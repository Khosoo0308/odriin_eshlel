import 'package:flutter/material.dart';

import '../data/quotes.dart';
import '../services/store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'card_studio_screen.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key, required this.store, this.initialCategory});

  final Store store;
  final String? initialCategory;

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  late String _category;

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory ?? 'Мэргэн ухаан';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(_category)),
        body: ListenableBuilder(
          listenable: widget.store,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in categories)
                    Pill(c,
                        selected: c == _category,
                        onTap: () => setState(() => _category = c)),
                ],
              ),
              const SizedBox(height: 16),
              for (final q in quotes.where((q) => q.category == _category))
                GestureDetector(
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => CardStudioScreen(
                                quote: q,
                                textScale: widget.store.textScale,
                              ))),
                  child: Panel(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(q.text,
                                  style: TextStyle(
                                      fontSize: 18 * widget.store.textScale)),
                              const SizedBox(height: 8),
                              Text(q.author,
                                  style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Хадгалах',
                          onPressed: () => widget.store.toggleSaved(q),
                          icon: Icon(
                              widget.store.isSaved(q)
                                  ? Icons.bookmark
                                  : Icons.bookmark_border,
                              color: accent),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
}
