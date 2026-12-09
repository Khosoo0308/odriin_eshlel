import 'package:flutter/material.dart';

import '../data/quotes.dart';
import '../services/store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'card_studio_screen.dart';
import 'mood_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store, required this.onSearch});

  final Store store;
  final VoidCallback onSearch;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Апп руу буцаж ороход огноо солигдсон бол шинэ эшлэл харуулна.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final now = DateTime.now();
    final quote = quoteOfDay(now, store.selectedCategories);
    final saved = store.isSaved(quote);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: PageTitle(
                '${mnWeekday(now)} · ${mnDate(now)}',
                'Өдрийн эшлэл',
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'Эшлэл хайх',
              onPressed: widget.onSearch,
              icon: const Icon(Icons.search),
            ),
          ],
        ),
        FilledButton.tonal(
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => MoodScreen(store: store))),
          child: const Text('Сэтгэл санаагаар эшлэл сонгох'),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => CardStudioScreen(
                        quote: quote,
                        textScale: store.textScale,
                      ))),
          child: Panel(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.format_quote, color: accent, size: 48),
                const SizedBox(height: 12),
                Text(quote.text,
                    style:
                        TextStyle(fontSize: 26 * store.textScale, height: 1.4)),
                const SizedBox(height: 32),
                Container(width: 48, height: 2, color: accent),
                const SizedBox(height: 12),
                Text(mnDate(now), style: Theme.of(context).textTheme.bodySmall),
                Text(quote.author,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => store.toggleSaved(quote),
                icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
                label: Text(saved ? 'Хадгалсан' : 'Хадгалах'),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
                tooltip: 'Хуваалцах',
                onPressed: () => shareQuote(quote),
                icon: const Icon(Icons.ios_share)),
            IconButton.filledTonal(
                tooltip: 'Хуулах',
                onPressed: () => copyQuote(context, quote),
                icon: const Icon(Icons.copy)),
          ],
        ),
      ],
    );
  }
}
