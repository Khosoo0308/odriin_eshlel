import 'package:flutter/material.dart';

import 'data/quotes.dart';
import 'screens/card_studio_screen.dart';
import 'screens/home_screen.dart';
import 'screens/saved_screen.dart';
import 'screens/search_screen.dart';
import 'screens/settings_screen.dart';
import 'services/quote_home_widget.dart';
import 'services/reminder.dart';
import 'services/store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await Store.open();
  await QuoteHomeWidget.sync(store.selectedCategories);
  try {
    await Reminder.init();
    await Reminder.sync(store);
  } catch (e) {
    debugPrint('Сануулга эхлүүлж чадсангүй: $e');
  }
  runApp(QuoteApp(store: store));
}

class QuoteApp extends StatelessWidget {
  const QuoteApp({super.key, required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) => MaterialApp(
          title: 'Өдрийн эшлэл',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(store.darkMode),
          home: Shell(store: store),
        ),
      );
}

class Shell extends StatefulWidget {
  const Shell({super.key, required this.store});

  final Store store;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tab = 0;
  bool _searchOpen = false;

  void _closeSearch() => setState(() => _searchOpen = false);

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final showingSearch = _tab == 0 && _searchOpen;

    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) => IndexedStack(
            index: showingSearch ? 4 : _tab,
            children: [
              ExcludeFocus(
                excluding: _tab != 0 || showingSearch,
                child: HomeScreen(
                  store: store,
                  onSearch: () => setState(() => _searchOpen = true),
                ),
              ),
              SavedScreen(store: store),
              CardStudioScreen(
                quote: quoteOfDay(DateTime.now(), store.selectedCategories),
                textScale: store.textScale,
              ),
              SettingsScreen(store: store),
              if (_searchOpen)
                ExcludeFocus(
                  excluding: !showingSearch,
                  child: SearchScreen(
                    store: store,
                    active: showingSearch,
                    onClose: _closeSearch,
                  ),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) {
          FocusManager.instance.primaryFocus?.unfocus();
          setState(() => _tab = i);
        },
        backgroundColor: Theme.of(context).colorScheme.surface,
        indicatorColor: Colors.transparent,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: accent),
            label: 'Нүүр',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark, color: accent),
            label: 'Хадгалсан',
          ),
          NavigationDestination(
            icon: Icon(Icons.style_outlined),
            selectedIcon: Icon(Icons.style, color: accent),
            label: 'Карт студи',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune),
            selectedIcon: Icon(Icons.tune, color: accent),
            label: 'Тохиргоо',
          ),
        ],
      ),
    );
  }
}
