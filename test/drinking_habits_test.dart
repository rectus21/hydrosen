import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/domain/backup.dart';
import 'package:hydrosen/domain/drinking_habits.dart';
import 'package:hydrosen/domain/reminder_planner.dart';
import 'package:hydrosen/domain/reminder_schedule.dart';
import 'package:hydrosen/domain/water_entry.dart';
import 'package:hydrosen/features/home/reminder_controller.dart';
import 'package:hydrosen/features/reminder/reminder_section.dart';
import 'package:shared_preferences/shared_preferences.dart';

DateTime at(int hour, [int minute = 0, int offset = 0]) =>
    DateTime(2026, 8, 15 + offset, hour, minute);
List<WaterEntry> logs(Iterable<int> days) => [
  for (final d in days)
    for (final m in [490, 555, 620, 750, 845, 940, 1110, 1190])
      WaterEntry(id: d * 2000 + m, amountMl: 200, time: at(0, m, -d)),
];
DrinkingHabits learn(List<WaterEntry> data, {int floor = 60}) =>
    DrinkingHabits.learn(data, at(10), start: 480, end: 1320, minimum: floor);

void main() {
  final history = logs([1, 2, 3, 4]);
  final habits = learn(history);
  final planner = ReminderPlanner(habits: habits);
  test(
    'Gün başına tek oy, yalnız son 14 tam gün, seyrek veride elle seçilen süre',
    () {
      expect(learn(logs([-1, 0, 1, 14, 15, 16])).days, [2, 2, 2]);
      expect(learn(logs([1, 2])).minutes, [60, 60, 60]);
      expect(learn(history.reversed.toList()).minutes, [75, 105, 90]);
      expect(learn(history, floor: 90).minutes, [90, 105, 90]);
      expect(
        learn([
          ...history,
          for (int i = 0; i < 30; i++)
            WaterEntry(id: i, amountMl: 200, time: at(8, i * 20, -5)),
        ]).minutes,
        [75, 105, 90],
      );
    },
  );
  test('Son içim, uyku sınırı, günlük sınır ve ertesi gün', () {
    expect(planner.plan(now: at(10), lastDrink: at(9, 10)).at, at(10, 25));
    expect(planner.plan(now: at(14), lastDrink: at(13, 25)).at, at(15, 10));
    expect(planner.plan(now: at(19), lastDrink: at(18, 50)).at, at(20, 20));
    expect(planner.plan(now: at(10), goalReached: true).at, at(9, 15, 1));
    expect(
      planner
          .plan(
            now: at(10),
            state: ReminderDayState(day: at(9), sent: 8),
          )
          .reason,
      ReminderQuiet.capReached,
    );
    expect(
      ReminderPlanner(habits: habits, enabledAt: at(21)).plan(now: at(21)).at,
      at(9, 15, 1),
    );
  });
  test('Gecikmiş bildirim uyku saatine taşmaz', () {
    final items = ReminderScheduleBuilder.build(
      planner: planner,
      now: at(22).subtract(const Duration(seconds: 2)),
    );
    expect(items.first.at, at(9, 15, 1));
  });

  test('Arka plan planı da aynı aralıkları uygular ve tekrar göndermez', () {
    final items = ReminderScheduleBuilder.build(planner: planner, now: at(8));
    expect(items.take(5).map((e) => e.at), [
      at(9, 15),
      at(10, 30),
      at(11, 45),
      at(13),
      at(14, 45),
    ]);
    expect(
      items.every((e) => e.kind == ReminderKind.normal && e.at.hour < 22),
      isTrue,
    );
    expect(items.firstWhere((e) => e.at.day == 16).at, at(9, 15, 1));
  });
  test('Ayar kalıcıdır, yedeklenir ve eski yedek sabit kalır', () async {
    SharedPreferences.setMockInitialValues({});
    final c = ReminderController(
      onDue: () {},
      now: () => at(8),
      historyProvider: () => history,
    );
    addTearDown(c.dispose);
    await c.load();
    expect(c.adaptive, isFalse);
    await c.configure(adaptiveValue: true);
    expect(c.enabled, isFalse);
    final restored = ReminderController(
      onDue: () {},
      now: () => at(8),
      historyProvider: () => history,
    );
    addTearDown(restored.dispose);
    await restored.load();
    expect(restored.plan.at, at(9, 15));
    final data = BackupCodec.encode(
      BackupData(entries: const [], reminder: c.settings),
    );
    expect(BackupCodec.decode(data).reminder!.adaptive, isTrue);
    await restored.apply(const ReminderSettings());
    expect(restored.adaptive, isFalse);
    expect(restored.plan.at, at(9));
  });
  testWidgets('Önizleme bildirimleri açmaz ve sabit aralığa geri döner', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final c = ReminderController(
      onDue: () {},
      now: () => at(8),
      historyProvider: () => history,
    );
    addTearDown(c.dispose);
    await c.load();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListenableBuilder(
            listenable: c,
            builder: (_, _) => ReminderSection(controller: c),
          ),
        ),
      ),
    );
    final tile = find.byKey(const ValueKey('adaptive-reminders'));
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.text('75 dk'), findsOneWidget);
    expect(find.text('105 dk'), findsOneWidget);
    expect(c.enabled, isFalse);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(c.planner.habits, isNull);
  });
}
