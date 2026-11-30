import 'package:flutter_test/flutter_test.dart';
import 'package:odriin_eshlel/data/quotes.dart';

void main() {
  final all = categories.toSet();

  test('Нэг өдрийн турш ижил эшлэл гарна', () {
    expect(quoteOfDay(DateTime(2026, 11, 30, 1), all).id, quoteOfDay(DateTime(2026, 11, 30, 23), all).id);
  });

  test('Дараагийн өдөр эшлэл солигдоно', () {
    expect(quoteOfDay(DateTime(2026, 11, 30), all).id, isNot(quoteOfDay(DateTime(2026, 12, 1), all).id));
  });

  test('Зөвхөн сонгосон сэдвээс гарна', () {
    for (var d = 1; d <= 30; d++) {
      expect(quoteOfDay(DateTime(2026, 11, d), {'Мэргэн ухаан'}).category, 'Мэргэн ухаан');
    }
  });

  test('Сэтгэл санаа бүрт эшлэл байна', () {
    for (final m in moods) {
      expect(quotesForMood(m), isNotEmpty, reason: m);
    }
  });

  test('id давхцахгүй, сэдэв зөв', () {
    expect(quotes.map((q) => q.id).toSet().length, quotes.length);
    expect(quotes.every((q) => categories.contains(q.category)), isTrue);
  });

  test('Монгол огноо', () {
    expect(mnDate(DateTime(2026, 11, 30)), '11-р сарын 30');
    expect(mnWeekday(DateTime(2026, 11, 30)), 'Даваа');
  });
}
