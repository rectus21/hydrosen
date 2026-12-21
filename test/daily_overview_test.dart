import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/data/water_repository.dart';
import 'package:hydrosen/domain/water_entry.dart';
import 'package:hydrosen/domain/drink_type.dart';
import 'package:hydrosen/features/home/daily_overview.dart';
import 'package:hydrosen/features/home/water_controller.dart';
import 'package:hydrosen/features/home/records_section.dart';

class _SlowRepo extends InMemoryWaterRepository {
  final gate = Completer<void>();
  int calls = 0;
  bool fail = false;
  @override
  Future<void> save(List<WaterEntry> entries) async {
    if (++calls == 1) await gate.future;
    if (fail) throw StateError('storage unavailable');
    await super.save(entries);
  }
}

void main() {
  final now = DateTime(2026, 1, 1, 14, 10);
  WaterEntry item(
    int day,
    int hour,
    int ml, {
    DrinkType drink = DrinkType.water,
  }) => WaterEntry(
    id: day * 100 + hour,
    time: DateTime(2026, 1, day, hour),
    amountMl: ml,
    drink: drink,
  );
  test(
    'Same local cutoff across New Year, sparse history and counted drinks',
    () {
      final entries = [
        item(1, 13, 250, drink: DrinkType.tea),
        item(1, 7, 300),
        item(0, 11, 600),
        item(-1, 13, 300),
        item(-1, 16, 900),
        item(-7, 10, 900),
      ];
      expect(DailyOverview(entries, now).average, isNull);
      final info = DailyOverview([...entries, item(-6, 18, 900)], now);
      expect(info.total, 500);
      expect(info.buckets, [0, 300, 200, 0]);
      expect(info.last!.drink, DrinkType.tea);
      expect(info.sampleDays, 3);
      expect(info.average, 300);
    },
  );
  test(
    'Fast additions persist in order, retry does not add another drink',
    () async {
      final repo = _SlowRepo();
      final controller = WaterController(repository: repo, now: () => now);
      await controller.load();
      final a = controller.add(200), b = controller.add(400);
      await Future<void>.delayed(Duration.zero);
      expect(repo.calls, 1);
      expect(controller.totalMl, 600);
      repo.gate.complete();
      await Future.wait([a, b]);
      expect((await repo.load()).length, 2);
      repo.fail = true;
      await controller.add(100);
      expect(controller.canRetrySave, isTrue);
      repo.fail = false;
      await controller.retrySave();
      expect(controller.saveFailed, isFalse);
      expect((await repo.load()).length, 3);
      expect(controller.totalMl, 700);
    },
  );
  testWidgets(
    'Daily detail fits large text, reacts to goal and uses exact remainder',
    (t) async {
      t.view.physicalSize = const Size(320, 580);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final c = WaterController(
        repository: InMemoryWaterRepository([item(1, 7, 1350)]),
        now: () => now,
      );
      await c.load();
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MediaQuery(
              data: const MediaQueryData(
                textScaler: TextScaler.linear(1.6),
                disableAnimations: true,
              ),
              child: DailyOverviewSheet(water: c, glassMl: 200),
            ),
          ),
        ),
      );
      expect(find.text('3 × 200 ml + 50 ml'), findsOneWidget);
      expect(t.takeException(), isNull);
      await c.add(650);
      await t.pump();
      expect(find.text('Günlük hedef tamamlandı'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
  testWidgets('Return to today from a past week', (t) async {
    final c = WaterController(
      repository: InMemoryWaterRepository(),
      now: () => now,
    );
    await c.load();
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RecordsSection(controller: c, onDelete: (_) {}),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.chevron_left));
    await t.pumpAndSettle();
    final button = find.byKey(const ValueKey('records-today'));
    expect(button, findsOneWidget);
    await t.tap(button);
    await t.pumpAndSettle();
    expect(button, findsNothing);
    expect(t.takeException(), isNull);
  });
}
