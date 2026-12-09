// Эшлэлийн өгөгдөл ба сонгох логик (Flutter-ээс хамааралгүй тул тестлэхэд хялбар).

const categories = <String>[
  'Урам зориг',
  'Мэргэн ухаан',
  'Зүйр цэцэн үг',
  'Хайр, нөхөрлөл',
  'Ажил, амжилт',
];

const moods = <String>[
  'Эрч хүчтэй',
  'Тайван',
  'Ядарсан',
  'Түгшсэн',
  'Баярласан',
  'Гунигтай',
];

class Quote {
  const Quote(this.id, this.text, this.author, this.category, this.moods);

  final int id;
  final String text;
  final String author;
  final String category;
  final List<String> moods;

  String get shareText => '«$text»\n— $author';
}

const _p = 'Монгол зүйр үг';

const quotes = <Quote>[
  Quote(1, 'Мянган бээрийн аялал нэг алхмаас эхэлдэг.', 'Лао Цзы', 'Урам зориг', ['Эрч хүчтэй', 'Түгшсэн']),
  Quote(2, 'Нүд хулчгар, гар баатар.', _p, 'Урам зориг', ['Түгшсэн', 'Ядарсан']),
  Quote(3, 'Өнөөдрийн ажлыг маргааш бүү тавь.', 'Ардын сургаал үг', 'Ажил, амжилт', ['Эрч хүчтэй']),
  Quote(4, 'Ажил хийвэл дуустал, давс хийвэл уустал.', _p, 'Ажил, амжилт', ['Эрч хүчтэй', 'Ядарсан']),
  Quote(5, 'Эрдэм сурахад эрт орой гэж үгүй.', _p, 'Мэргэн ухаан', ['Тайван', 'Гунигтай']),
  Quote(6, 'Мэдлэг бол хүч.', 'Фрэнсис Бэкон', 'Мэргэн ухаан', ['Эрч хүчтэй']),
  Quote(7, 'Өөрийгөө таньж мэд.', 'Дельфийн сургаал', 'Мэргэн ухаан', ['Тайван', 'Түгшсэн']),
  Quote(8, 'Дуслыг хураавал далай, дуулсныг хураавал эрдэм.', _p, 'Зүйр цэцэн үг', ['Тайван', 'Ядарсан']),
  Quote(9, 'Уул үзээгүй байж хормойгоо бүү шуу.', _p, 'Зүйр цэцэн үг', ['Тайван', 'Түгшсэн']),
  Quote(10, 'Яарвал даарна.', _p, 'Зүйр цэцэн үг', ['Түгшсэн', 'Ядарсан']),
  Quote(11, 'Ганц мод гал болохгүй, ганц хүн айл болохгүй.', _p, 'Хайр, нөхөрлөл', ['Гунигтай', 'Баярласан']),
  Quote(12, 'Нөхрийн сайныг ханилж мэднэ, агтын сайныг унаж мэднэ.', _p, 'Хайр, нөхөрлөл', ['Баярласан', 'Тайван']),
  Quote(13, 'Эвтэй дөрвөн шаазгай эвгүй зургаан бараас хүчтэй.', _p, 'Хайр, нөхөрлөл', ['Баярласан', 'Гунигтай']),
  Quote(14, 'Хүний эрхээр жаргахаар өөрийн эрхээр зов.', _p, 'Урам зориг', ['Гунигтай', 'Эрч хүчтэй']),
  Quote(15, 'Эрдэмт хүн даруу, эрдэнэт уул дүнхүү.', _p, 'Мэргэн ухаан', ['Баярласан', 'Тайван']),
];

List<Quote> dailyQuotePool(Set<String> selected) {
  final pool = quotes.where((q) => selected.contains(q.category)).toList();
  return pool.isEmpty ? quotes : pool;
}

/// Тухайн өдрийн эшлэл: нэг өдрийн турш ижил, дараагийн өдөр солигдоно.
Quote quoteOfDay(DateTime date, Set<String> selected) {
  final pool = dailyQuotePool(selected);
  final day = DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
  return pool[day % pool.length];
}

List<Quote> quotesForMood(String mood) => quotes.where((q) => q.moods.contains(mood)).toList();

const _weekdays = ['Даваа', 'Мягмар', 'Лхагва', 'Пүрэв', 'Баасан', 'Бямба', 'Ням'];

String mnDate(DateTime d) => '${d.month}-р сарын ${d.day}';
String mnWeekday(DateTime d) => _weekdays[d.weekday - 1];
