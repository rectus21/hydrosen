import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/app/app.dart';
import 'package:hydrosen/data/settings_repository.dart';
import 'package:hydrosen/data/water_repository.dart';
import 'package:hydrosen/domain/app_settings.dart';
import 'package:hydrosen/domain/daily_missions.dart';
import 'package:hydrosen/domain/drink_type.dart';
import 'package:hydrosen/domain/water_entry.dart';
import 'package:hydrosen/features/home/water_controller.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final day = DateTime(2026, 1, 1, 10);
  WaterEntry entry(int minute) => WaterEntry(
    id: minute,
    amountMl: 200,
    time: day.add(Duration(minutes: minute)),
  );
  test('Only today and at least 60 minutes between first and last count', () {
    expect(DailyMissions([entry(-700)], day, 500).stars, 0);
    expect(DailyMissions([entry(59), entry(0)], day, 500).stars, 1);
    expect(DailyMissions([entry(60), entry(0)], day, 500).stars, 2);
    expect(DailyMissions([entry(0), entry(1), entry(2)], day, 500).stars, 2);
    expect(DailyMissions([entry(60), entry(0), entry(8)], day, 500).stars, 3);
    expect(
      DailyMissions([entry(0).copyWith(drink: DrinkType.tea)], day, 500).total,
      160,
    );
  });
  test('Stars follow edit, undo, goal changes and midnight', () async {
    var now = day;
    final water = WaterController(
      repository: InMemoryWaterRepository([entry(-80), entry(0)]),
      now: () => now,
      goalMl: 500,
    );
    await water.load();
    int stars() => DailyMissions(water.todayEntries, now, water.goalMl).stars;
    expect(stars(), 2);
    await water.add(100);
    expect(stars(), 3);
    await water.undo();
    expect(stars(), 2);
    await water.remove(-80);
    expect(stars(), 1);
    water.goalMl = 200;
    expect(stars(), 2);
    now = DateTime(2026, 1, 2);
    await water.refresh();
    expect(stars(), 0);
    water.dispose();
  });
  testWidgets(
    'Mission sheet follows the named character and closes without writing',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(() {
        tester.view.reset();
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
      });
      final repo = InMemoryWaterRepository();
      await tester.pumpWidget(
        HydroSenApp(
          repository: repo,
          settingsRepository: InMemorySettingsRepository(
            AppSettings(
              theme: ThermosTheme.byId('kedi'),
              bottleNames: const {'kedi': 'Minnoş'},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('0/3'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('missions-open')));
      await tester.pumpAndSettle();
      expect(find.text('Minnoş'), findsOneWidget);
      expect(find.text('Güne yay'), findsOneWidget);
      final close = find.byKey(const ValueKey('missions-close'));
      await tester.ensureVisible(close);
      await tester.pumpAndSettle();
      await tester.tap(close);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('missions-card')), findsNothing);
      expect(await repo.load(), isEmpty);
    },
  );

  testWidgets(
    'Mission card stays inside nested phone and shows all three stars',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final now = DateTime.now();
      final midnight = DateTime(now.year, now.month, now.day);
      final repo = InMemoryWaterRepository([
        WaterEntry(id: 1, amountMl: 1200, time: midnight),
        WaterEntry(
          id: 2,
          amountMl: 800,
          time: midnight.add(const Duration(hours: 1)),
        ),
      ]);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 360,
              child: HydroSenApp(
                repository: repo,
                settingsRepository: InMemorySettingsRepository(),
              ),
            ),
          ),
        ),
      );
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('3/3'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('missions-open')));
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Üç yıldız da senin!'), findsOneWidget);
      final rect = tester.getRect(find.byKey(const ValueKey('missions-close')));
      expect(rect.right, lessThanOrEqualTo(360));
      expect(tester.takeException(), isNull);
    },
  );
}
