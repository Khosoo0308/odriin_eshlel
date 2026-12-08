import 'package:flutter/material.dart';

import '../data/quotes.dart';
import '../services/quote_home_widget.dart';
import '../services/reminder.dart';
import '../services/store.dart';
import '../widgets.dart';
import 'category_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.store});

  final Store store;

  Future<void> _toggleReminder(BuildContext context, bool on) async {
    if (on && !await Reminder.requestPermission()) {
      if (context.mounted)
        showMessage(context, 'Энэ төхөөрөмж дээр мэдэгдлийн зөвшөөрөл алга');
      return;
    }
    await store.setReminderOn(on);
    await Reminder.sync(store);
  }

  Future<void> _pickTime(BuildContext context) async {
    final time = await showTimePicker(
      context: context,
      initialTime:
          TimeOfDay(hour: store.reminderHour, minute: store.reminderMinute),
    );
    if (time == null) return;
    await store.setReminderTime(time.hour, time.minute);
    await Reminder.sync(store);
  }

  @override
  Widget build(BuildContext context) {
    String two(int n) => n.toString().padLeft(2, '0');
    const heading = TextStyle(fontWeight: FontWeight.bold, fontSize: 16);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const PageTitle('Өөрт тохируулах', 'Тохиргоо'),
        Panel(
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Өдөр бүрийн сануулга', style: heading),
                subtitle: const Text('Шинэ эшлэл гарахад мэдэгдэнэ'),
                value: store.reminderOn,
                onChanged: (v) => _toggleReminder(context, v),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Илгээх цаг'),
                trailing: FilledButton.tonal(
                  onPressed: () => _pickTime(context),
                  child: Text(
                      '${two(store.reminderHour)}:${two(store.reminderMinute)}'),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Өдөр'),
                trailing: DropdownButton<int>(
                  value: store.reminderDays,
                  underline: const SizedBox(),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('Өдөр бүр')),
                    DropdownMenuItem(value: 1, child: Text('Ажлын өдөр')),
                    DropdownMenuItem(value: 2, child: Text('Амралтын өдөр')),
                  ],
                  onChanged: (v) async {
                    await store.setReminderDays(v!);
                    await Reminder.sync(store);
                  },
                ),
              ),
            ],
          ),
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Сэдвүүд', style: heading),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in categories)
                    Pill(c,
                        selected: store.selectedCategories.contains(c),
                        onTap: () async {
                          await store.toggleCategory(c);
                          await QuoteHomeWidget.sync(store.selectedCategories);
                        }),
                ],
              ),
              TextButton(
                onPressed: () {
                  final selected = store.selectedCategories.isNotEmpty
                      ? store.selectedCategories.last
                      : null;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CategoryScreen(
                          store: store, initialCategory: selected),
                    ),
                  );
                },
                child: const Text('Сэдвээр эшлэл үзэх'),
              ),
            ],
          ),
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Харагдац', style: heading),
              const SizedBox(height: 4),
              const Text('Бичгийн хэмжээ'),
              const SizedBox(height: 8),
              SegmentedButton<int>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 0, label: Text('Жижиг')),
                  ButtonSegment(value: 1, label: Text('Дунд')),
                  ButtonSegment(value: 2, label: Text('Том')),
                ],
                selected: {store.textSize},
                onSelectionChanged: (s) => store.setTextSize(s.first),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Харанхуй горим'),
                value: store.darkMode,
                onChanged: store.setDarkMode,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
