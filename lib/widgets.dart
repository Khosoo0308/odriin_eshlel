import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import 'data/quotes.dart';
import 'theme.dart';

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(20)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          child: Padding(padding: padding, child: child),
        ),
      );
}

class PageTitle extends StatelessWidget {
  const PageTitle(this.caption, this.title, {super.key});

  final String caption;
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(caption, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600)),
          ],
        ),
      );
}

class Pill extends StatelessWidget {
  const Pill(this.label, {super.key, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        selectedColor: accent,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        labelStyle: TextStyle(color: selected ? navy : Theme.of(context).colorScheme.onSurface),
        shape: const StadiumBorder(),
        side: BorderSide.none,
      );
}

Future<void> copyQuote(BuildContext context, Quote q) async {
  await Clipboard.setData(ClipboardData(text: q.shareText));
  if (context.mounted) showMessage(context, 'Эшлэлийг хууллаа');
}

Future<void> shareQuote(Quote q) => Share.share(q.shareText);

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}
