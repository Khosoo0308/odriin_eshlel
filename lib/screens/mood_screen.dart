import 'package:flutter/material.dart';

import '../data/quotes.dart';
import '../services/store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'card_studio_screen.dart';

class MoodScreen extends StatefulWidget {
  const MoodScreen({super.key, required this.store});

  final Store store;

  @override
  State<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends State<MoodScreen> {
  String _mood = moods.first;
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final list = quotesForMood(_mood);
    final quote = list[_index % list.length];

    return Scaffold(
      appBar: AppBar(),
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Өнөөдөр өөрийгөө хэрхэн мэдэрч байна?',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Сэтгэл санаагаа сонго. Танд тохирох эшлэлийг олъё.'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in moods)
                  Pill(m, selected: m == _mood, onTap: () => setState(() {
                        _mood = m;
                        _index = 0;
                      })),
              ],
            ),
            const SizedBox(height: 16),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• $_mood өдөр'),
                  const SizedBox(height: 24),
                  Text(quote.text, style: TextStyle(fontSize: 22 * widget.store.textScale)),
                  const SizedBox(height: 24),
                  Container(width: 48, height: 2, color: accent),
                  const SizedBox(height: 8),
                  Text(quote.author),
                ],
              ),
            ),
            TextButton.icon(
              onPressed: () => setState(() => _index++),
              icon: const Icon(Icons.refresh),
              label: const Text('Өөр эшлэл'),
            ),
            FilledButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CardStudioScreen(
                    quote: quote,
                    textScale: widget.store.textScale,
                  ),
                ),
              ),
              child: const Text('Карт болгон загварчлах'),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => widget.store.toggleSaved(quote),
              child: Text(widget.store.isSaved(quote) ? 'Хадгалсан' : 'Хадгалах'),
            ),
          ],
        ),
      ),
    );
  }
}
