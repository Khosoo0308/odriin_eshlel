import 'package:flutter/material.dart';

import '../data/quotes.dart';
import '../services/store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'card_studio_screen.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key, required this.store});

  final Store store;

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  String? _filter; // null = бүгд

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final saved = store.saved;
    final list = quotes
        .where((q) =>
            saved.containsKey(q.id) &&
            (_filter == null || q.category == _filter))
        .toList()
      ..sort((a, b) => saved[b.id]!.compareTo(saved[a.id]!));

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 20),
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: PageTitle('Таны цуглуулга', 'Хадгалсан'),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              for (final c in <String?>[null, ...categories])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Pill(c ?? 'Бүгд',
                      selected: _filter == c,
                      onTap: () => setState(() => _filter = c)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (list.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 80),
            child: Text('Хадгалсан эшлэл алга.', textAlign: TextAlign.center),
          ),
        for (final q in list)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GestureDetector(
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => CardStudioScreen(quote: q))),
              child: Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(q.text,
                        style: TextStyle(fontSize: 18 * store.textScale)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(q.author,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              Text(mnDate(saved[q.id]!),
                                  style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Хасах',
                          onPressed: () => store.toggleSaved(q),
                          icon: const Icon(Icons.bookmark, color: accent),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
