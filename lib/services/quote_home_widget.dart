import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/quotes.dart';

class QuoteHomeWidget {
  static const _channel = MethodChannel('odriin_eshlel/quote_widget');

  static Future<void> sync(Set<String> selectedCategories) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

    final quotes = dailyQuotePool(selectedCategories);
    final encodedQuotes = jsonEncode([
      for (final quote in quotes) {'text': quote.text, 'author': quote.author},
    ]);
    try {
      await _channel.invokeMethod<void>('syncQuotes', encodedQuotes);
    } on Exception catch (error) {
      debugPrint('Эшлэлийн виджетийг шинэчилж чадсангүй: $error');
    }
  }
}
