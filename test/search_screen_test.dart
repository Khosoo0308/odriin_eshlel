import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:odriin_eshlel/data/quotes.dart';
import 'package:odriin_eshlel/main.dart';
import 'package:odriin_eshlel/services/store.dart';

void main() {
  late Directory storage;
  late Store store;

  setUp(() async {
    storage = await Directory.systemTemp.createTemp('quote_search_test');
    Hive.init(storage.path);
    store = Store(await Hive.openBox('search'));
  });

  tearDown(() async {
    store.dispose();
    await Hive.close();
    await storage.delete(recursive: true);
  });

  testWidgets(
      'Search matches quote text and author and filters to saved quotes',
      (tester) async {
    tester.view.physicalSize = const Size(400, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final bacon = quotes.firstWhere((quote) => quote.author == 'Фрэнсис Бэкон');
    final lao = quotes.firstWhere((quote) => quote.author == 'Лао Цзы');
    await tester.runAsync(() => store.toggleSaved(bacon));

    await tester.pumpWidget(QuoteApp(store: store));
    await tester.tap(find.byTooltip('Эшлэл хайх'));
    await tester.pumpAndSettle();
    expect(find.text('Ангилал'), findsOneWidget);

    final search = find.byType(TextField);
    await tester.enterText(search, '  МЭДЛЭГ   ХҮЧ ');
    await tester.pumpAndSettle();
    expect(find.text(bacon.text), findsOneWidget);
    expect(find.text(lao.text), findsNothing);

    await tester.enterText(search, 'ЛАО-ЦЗЫ');
    await tester.pumpAndSettle();
    expect(find.text(lao.text), findsOneWidget);

    await tester.tap(find.text('Зөвхөн хадгалсан'));
    await tester.pumpAndSettle();
    expect(find.text('Тохирох хадгалсан эшлэл олдсонгүй.'), findsOneWidget);
    expect(find.text(lao.text), findsNothing);

    await tester.enterText(search, 'бэкон');
    await tester.pumpAndSettle();
    expect(find.text(bacon.text), findsOneWidget);

    await tester.tap(find.text(bacon.text));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(search).controller!.text, 'бэкон');

    await tester.tap(find.byTooltip('Буцах'));
    await tester.pumpAndSettle();
    expect(find.text('Ангилал'), findsOneWidget);
    expect(tester.widget<TextField>(search).controller!.text, isEmpty);
    expect(
        tester.widget<FilterChip>(find.byType(FilterChip)).selected, isFalse);

    await tester.enterText(search, 'бэкон');
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Ангилал'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(search, findsNothing);
    expect(find.byTooltip('Эшлэл хайх'), findsOneWidget);
  });
}
