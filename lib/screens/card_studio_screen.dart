import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';

import '../data/quotes.dart';
import '../theme.dart';
import '../widgets.dart';

class _Style {
  const _Style(this.name, this.background, this.text, this.mark);

  final String name;
  final Color background;
  final Color text;
  final Color mark;
}

const _styles = [
  _Style('Шөнийн тэнгэр', navyCard, Colors.white, accent),
  _Style('Наран жаргах', accent, navy, navy),
  _Style('Ой мод', Color(0xFF14470C), Colors.white, accent),
  _Style('Цагаан цаас', Colors.white, navy, accent),
];

class CardStudioScreen extends StatefulWidget {
  const CardStudioScreen({
    super.key,
    required this.quote,
    required this.textScale,
  });

  final Quote quote;
  final double textScale;

  @override
  State<CardStudioScreen> createState() => _CardStudioScreenState();
}

class _CardStudioScreenState extends State<CardStudioScreen> {
  final _cardKey = GlobalKey();
  int _selected = 0;

  /// Картыг PNG зураг болгоно.
  Future<Uint8List> _capture() async {
    final boundary = _cardKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  }

  Future<void> _save() async {
    try {
      await Gal.putImageBytes(await _capture(), name: 'eshlel_${widget.quote.id}');
      if (mounted) showMessage(context, 'Зургийн санд хадгаллаа');
    } catch (e) {
      if (mounted) showMessage(context, 'Хадгалж чадсангүй. Зөвшөөрлөө шалгана уу.');
    }
  }

  Future<void> _share() async {
    try {
      final file = XFile.fromData(await _capture(), mimeType: 'image/png', name: 'eshlel.png');
      await Share.shareXFiles([file], text: widget.quote.shareText);
    } catch (e) {
      if (mounted) showMessage(context, 'Хуваалцаж чадсангүй');
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = _styles[_selected];
    return Scaffold(
      appBar: AppBar(title: const Text('Карт студи')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          RepaintBoundary(
            key: _cardKey,
            child: Container(
              padding: const EdgeInsets.all(32),
              color: style.background,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.format_quote, color: style.mark, size: 48),
                  const SizedBox(height: 24),
                  Text(
                    widget.quote.text,
                    style: TextStyle(
                      fontSize: 24 * widget.textScale,
                      height: 1.4,
                      color: style.text,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(widget.quote.author, style: TextStyle(color: style.text)),
                  const SizedBox(height: 40),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text('Өдрийн эшлэл',
                        style: TextStyle(color: style.mark, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Загвар сонгох'),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < _styles.length; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: InkWell(
                    onTap: () => setState(() => _selected = i),
                    child: Container(
                      width: 52,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _styles[i].background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: i == _selected ? accent : Colors.grey, width: i == _selected ? 3 : 1),
                      ),
                      child: Text('Aa', style: TextStyle(color: _styles[i].text, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(style.name),
          const SizedBox(height: 32),
          Row(
            children: [
              if (!kIsWeb)
                Expanded(child: FilledButton(onPressed: _save, child: const Text('Зургаар хадгалах'))),
              const SizedBox(width: 8),
              IconButton.filledTonal(tooltip: 'Хуваалцах', onPressed: _share, icon: const Icon(Icons.ios_share)),
            ],
          ),
        ],
      ),
    );
  }
}
