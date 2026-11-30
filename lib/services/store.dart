import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../data/quotes.dart';

/// Hive (NoSQL, түлхүүр-утга) дээр хадгалагдах апп-ын төлөв.
class Store extends ChangeNotifier {
  Store(this._box);

  final Box _box;

  static Future<Store> open() async {
    await Hive.initFlutter();
    return Store(await Hive.openBox('odriin_eshlel'));
  }

  T _get<T>(String key, T fallback) => _box.get(key, defaultValue: fallback) as T;

  Future<void> _put(String key, Object value) async {
    await _box.put(key, value);
    notifyListeners();
  }

  /// Хадгалсан эшлэлүүд: {эшлэлийн id: хадгалсан огноо}
  Map<int, DateTime> get saved {
    final raw = _box.get('saved', defaultValue: {}) as Map;
    return raw.map((k, v) => MapEntry(int.parse(k as String), DateTime.parse(v as String)));
  }

  bool isSaved(Quote q) => saved.containsKey(q.id);

  Future<void> toggleSaved(Quote q) {
    final map = saved;
    if (map.remove(q.id) == null) map[q.id] = DateTime.now();
    return _put('saved', map.map((k, v) => MapEntry('$k', v.toIso8601String())));
  }

  Set<String> get selectedCategories =>
      (_box.get('categories', defaultValue: categories) as List).cast<String>().toSet();

  Future<void> toggleCategory(String c) {
    final set = selectedCategories;
    if (set.contains(c)) {
      if (set.length == 1) return Future.value(); // дор хаяж нэг сэдэв үлдэнэ
      set.remove(c);
    } else {
      set.add(c);
    }
    return _put('categories', set.toList());
  }

  bool get darkMode => _get('dark', true);
  Future<void> setDarkMode(bool v) => _put('dark', v);

  int get textSize => _get('textSize', 1); // 0 жижиг, 1 дунд, 2 том
  double get textScale => const [0.85, 1.0, 1.2][textSize];
  Future<void> setTextSize(int v) => _put('textSize', v);

  bool get reminderOn => _get('reminderOn', false);
  Future<void> setReminderOn(bool v) => _put('reminderOn', v);

  int get reminderHour => _get('hour', 8);
  int get reminderMinute => _get('minute', 0);
  Future<void> setReminderTime(int h, int m) async {
    await _put('hour', h);
    await _put('minute', m);
  }

  int get reminderDays => _get('days', 0); // 0 өдөр бүр, 1 ажлын, 2 амралтын
  Future<void> setReminderDays(int v) => _put('days', v);
}
