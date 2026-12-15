import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/data/water_repository.dart';
import 'package:hydrosen/domain/water_entry.dart';
import 'package:hydrosen/features/home/water_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SlowRepo extends InMemoryWaterRepository {
  final gate = Completer<void>();
  final writes = <DateTime>[];
  @override
  Future<void> saveDay(DateTime day, List<WaterEntry> entries) async {
    writes.add(day);
    await gate.future;
    await super.saveDay(day, entries);
  }
}

void main() {
  test(
    'Gece yarısında önceki günün geri al işlemi ve toplamı sıfırlanır',
    () async {
      var now = DateTime(2026, 12, 31, 23, 59);
      final repo = SlowRepo();
      final c = WaterController(repository: repo, now: () => now);
      await c.load();
      final a = c.add(200);
      final b = c.add(250);
      now = DateTime(2027);
      c.refreshDay();
      expect(c.totalMl, 0);
      expect(await c.undo(), isFalse);
      final d = c.add(100);
      await Future<void>.delayed(Duration.zero);
      expect(repo.writes, [DateTime(2026, 12, 31)]);
      repo.gate.complete();
      await Future.wait([a, b, d]);
      expect((await repo.load()).map((e) => e.amountMl), [200, 250, 100]);
      expect(c.totalMl, 100);
      now = DateTime(2026, 12, 31);
      c.refreshDay();
      expect(c.totalMl, 450);
    },
  );

  test(
    'Son bardak silindiğinde eski kayıttan geri gelmez, diğer gün korunur',
    () async {
      SharedPreferences.setMockInitialValues({
        SharedPrefsWaterRepository.key: '[{"id":1,"ml":250,"t":"2026-11-10"},{"id":2,"ml":200,"t":"2026-11-11"}]',
      });
      final repo = SharedPrefsWaterRepository();
      final c = WaterController(
        repository: repo,
        now: () => DateTime(2026, 11, 11),
      );
      await c.load();
      expect(c.totalMl, 200);
      await c.remove(2);
      expect((await repo.load()).single.id, 1);
      await c.undo();
      expect((await repo.load()).map((e) => e.id), unorderedEquals([1, 2]));
    },
  );
}
